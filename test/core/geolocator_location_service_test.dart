import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:ssm_driver/core/services/location/device_location.dart';
import 'package:ssm_driver/core/services/location/location_failure.dart';
import 'package:ssm_driver/core/services/location/location_service.dart';

Position _position({
  DateTime? timestamp,
  double accuracy = 5,
  double heading = 90,
  double speed = 3,
}) => Position(
  latitude: 30.0444,
  longitude: 31.2357,
  timestamp: timestamp ?? DateTime.now(),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: heading,
  headingAccuracy: 0,
  speed: speed,
  speedAccuracy: 0,
);

/// Scripted stand-in for the native geolocator plugin.
class _FakeGeolocator extends GeolocatorPlatform {
  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;

  /// What the system prompt answers.
  LocationPermission permissionAfterRequest = LocationPermission.whileInUse;
  Object? currentPositionError;
  Position currentPosition = _position();

  int permissionRequests = 0;
  int currentPositionCalls = 0;
  int streamsOpened = 0;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;
  StreamController<Position>? stream;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    permissionRequests++;
    return permission = permissionAfterRequest;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    currentPositionCalls++;
    final Object? error = currentPositionError;
    if (error != null) throw error;
    return currentPosition;
  }

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) {
    streamsOpened++;
    final StreamController<Position> controller = StreamController<Position>();
    stream = controller;
    return controller.stream;
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpened++;
    return true;
  }
}

LocationIssue? _issue(Either<LocationFailure, DeviceLocation> result) =>
    result.fold((LocationFailure f) => f.issue, (_) => null);

void main() {
  late _FakeGeolocator platform;
  late GeolocatorLocationService service;

  setUp(() {
    platform = _FakeGeolocator();
    GeolocatorPlatform.instance = platform;
    service = GeolocatorLocationService();
  });

  tearDown(() => service.stopBackgroundUpdates());

  group('currentLocation permissions', () {
    test('location services off → serviceDisabled', () async {
      platform.serviceEnabled = false;

      final result = await service.currentLocation(requestPermission: true);

      expect(_issue(result), LocationIssue.serviceDisabled);
      expect(platform.permissionRequests, 0);
    });

    test('undecided without requestPermission → denied, no prompt', () async {
      platform.permission = LocationPermission.denied;

      final result = await service.currentLocation();

      expect(_issue(result), LocationIssue.permissionDenied);
      expect(platform.permissionRequests, 0);
      expect(platform.currentPositionCalls, 0);
    });

    test('undecided with requestPermission → prompts, granted → fix', () async {
      platform.permission = LocationPermission.denied;
      platform.permissionAfterRequest = LocationPermission.whileInUse;

      final result = await service.currentLocation(requestPermission: true);

      expect(platform.permissionRequests, 1);
      expect(result.isRight(), isTrue);
    });

    test('prompt declined → permissionDenied', () async {
      platform.permission = LocationPermission.denied;
      platform.permissionAfterRequest = LocationPermission.denied;

      final result = await service.currentLocation(requestPermission: true);

      expect(_issue(result), LocationIssue.permissionDenied);
      expect(platform.currentPositionCalls, 0);
    });

    test('blocked → deniedForever and never re-prompts', () async {
      platform.permission = LocationPermission.deniedForever;

      final result = await service.currentLocation(requestPermission: true);

      expect(_issue(result), LocationIssue.permissionDeniedForever);
      expect(platform.permissionRequests, 0);
    });

    test('"always" permission gives a fix', () async {
      platform.permission = LocationPermission.always;

      final result = await service.currentLocation();

      expect(result.isRight(), isTrue);
    });
  });

  group('currentLocation errors never escape', () {
    test('timeout → unavailable', () async {
      platform.currentPositionError = TimeoutException('no fix');

      final result = await service.currentLocation();

      expect(_issue(result), LocationIssue.unavailable);
    });

    test('a prompt already open → unavailable', () async {
      platform.permission = LocationPermission.denied;
      platform.permissionAfterRequest = LocationPermission.whileInUse;
      platform.currentPositionError =
          const PermissionRequestInProgressException("prompt open");

      final result = await service.currentLocation(requestPermission: true);

      expect(_issue(result), LocationIssue.unavailable);
    });

    test('service switched off mid-request → unavailable', () async {
      platform.currentPositionError = const LocationServiceDisabledException();

      final result = await service.currentLocation();

      expect(_issue(result), LocationIssue.unavailable);
    });
  });

  test('negative "unknown" platform values map to null', () async {
    platform.currentPosition = _position(accuracy: -1, heading: -1, speed: -1);

    final DeviceLocation fix = (await service.currentLocation()).fold(
      (_) => throw StateError('expected a fix'),
      (DeviceLocation l) => l,
    );

    expect(fix.latitude, 30.0444);
    expect(fix.accuracy, isNull);
    expect(fix.heading, isNull);
    expect(fix.speed, isNull);
  });

  group('background updates', () {
    test('without permission → false, no stream opened', () async {
      platform.permission = LocationPermission.denied;

      expect(await service.startBackgroundUpdates(), isFalse);
      expect(platform.streamsOpened, 0);
    });

    test('with permission → true once the first fix arrives', () async {
      final Future<bool> started = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.add(_position());

      expect(await started, isTrue);
    });

    test('is idempotent', () async {
      final Future<bool> started = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.add(_position());
      await started;

      expect(await service.startBackgroundUpdates(), isTrue);
      expect(platform.streamsOpened, 1);
    });

    test('a stream error → false, and the next start reopens it', () async {
      final Future<bool> started = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.addError(const LocationServiceDisabledException());
      expect(await started, isFalse);

      final Future<bool> restarted = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.add(_position());

      expect(await restarted, isTrue);
      expect(platform.streamsOpened, 2);
    });

    test('a fresh streamed fix answers currentLocation from memory', () async {
      final Future<bool> started = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.add(_position());
      await started;

      final result = await service.currentLocation();

      expect(result.isRight(), isTrue);
      expect(platform.currentPositionCalls, 0);
    });

    test('a stale streamed fix asks the platform again', () async {
      final Future<bool> started = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.add(
        _position(
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      );
      await started;

      await service.currentLocation();

      expect(platform.currentPositionCalls, 1);
    });

    test('stop cancels the stream', () async {
      final Future<bool> started = service.startBackgroundUpdates();
      await pumpEventQueue();
      platform.stream!.add(_position());
      await started;
      final StreamController<Position> stream = platform.stream!;

      await service.stopBackgroundUpdates();

      expect(stream.hasListener, isFalse);
    });
  });

  test('settings shortcuts reach the platform', () async {
    await service.openAppSettings();
    await service.openLocationSettings();

    expect(platform.appSettingsOpened, 1);
    expect(platform.locationSettingsOpened, 1);
  });
}
