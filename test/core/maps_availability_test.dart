import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_driver/core/services/maps/maps_availability.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = NativeMapsAvailability.defaultChannel;

  void answer(Future<Object?> Function(MethodCall call) handler) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, handler);

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  test('asks the host app via isConfigured', () async {
    String? asked;
    answer((MethodCall call) async {
      asked = call.method;
      return true;
    });

    await NativeMapsAvailability.load();

    expect(asked, 'isConfigured');
  });

  test('key configured → available', () async {
    answer((_) async => true);

    expect((await NativeMapsAvailability.load()).isAvailable, isTrue);
  });

  test('key missing → unavailable', () async {
    answer((_) async => false);

    expect((await NativeMapsAvailability.load()).isAvailable, isFalse);
  });

  test('null answer → unavailable', () async {
    answer((_) async => null);

    expect((await NativeMapsAvailability.load()).isAvailable, isFalse);
  });

  test('platform error → unavailable, never throws', () async {
    answer((_) async => throw PlatformException(code: 'boom'));

    expect((await NativeMapsAvailability.load()).isAvailable, isFalse);
  });

  test('no native handler → unavailable, never throws', () async {
    expect((await NativeMapsAvailability.load()).isAvailable, isFalse);
  });
}
