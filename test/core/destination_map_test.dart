import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ssm_driver/core/services/maps/maps_availability.dart';
import 'package:ssm_driver/core/theme/app_colors.dart';
import 'package:ssm_driver/core/theme/app_theme.dart';
import 'package:ssm_driver/core/widgets/destination_map.dart';
import 'package:ssm_driver/core/widgets/map_placeholder.dart';

Future<void> _pump(
  WidgetTester tester, {
  required double? latitude,
  required double? longitude,
}) => tester.pumpWidget(
  ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      theme: appTheme,
      home: Scaffold(
        body: DestinationMap(
          latitude: latitude,
          longitude: longitude,
          markerTitle: 'Store',
        ),
      ),
    ),
  ),
);

void main() {
  final GetIt sl = GetIt.instance;

  setUp(() async {
    await sl.reset();
    sl.registerSingleton<AppColors>(AppColors.light);
  });

  tearDown(() => sl.reset());

  group('never builds a native map it would crash on', () {
    testWidgets('no Maps key (iOS SDK uninitialised) → placeholder', (
      WidgetTester tester,
    ) async {
      sl.registerSingleton<MapsAvailability>(
        const NativeMapsAvailability(false),
      );

      await _pump(tester, latitude: 30.04, longitude: 31.23);

      expect(find.byType(MapPlaceholder), findsOneWidget);
      expect(find.byType(GoogleMap), findsNothing);
    });

    testWidgets('availability not registered → placeholder', (
      WidgetTester tester,
    ) async {
      await _pump(tester, latitude: 30.04, longitude: 31.23);

      expect(find.byType(GoogleMap), findsNothing);
    });

    testWidgets('no coordinates → placeholder', (WidgetTester tester) async {
      sl.registerSingleton<MapsAvailability>(
        const NativeMapsAvailability(true),
      );

      await _pump(tester, latitude: null, longitude: 31.23);

      expect(find.byType(MapPlaceholder), findsOneWidget);
      expect(find.byType(GoogleMap), findsNothing);
    });

    testWidgets('NaN coordinates → placeholder', (WidgetTester tester) async {
      sl.registerSingleton<MapsAvailability>(
        const NativeMapsAvailability(true),
      );

      await _pump(tester, latitude: double.nan, longitude: 31.23);

      expect(find.byType(GoogleMap), findsNothing);
    });
  });

  group('isValidCoordinate', () {
    test('accepts real coordinates and the edges', () {
      expect(DestinationMap.isValidCoordinate(30.04, 31.23), isTrue);
      expect(DestinationMap.isValidCoordinate(-90, 180), isTrue);
      expect(DestinationMap.isValidCoordinate(0, 0), isTrue);
    });

    test('rejects null, non-finite and out-of-range values', () {
      expect(DestinationMap.isValidCoordinate(null, 31), isFalse);
      expect(DestinationMap.isValidCoordinate(30, null), isFalse);
      expect(DestinationMap.isValidCoordinate(double.nan, 31), isFalse);
      expect(DestinationMap.isValidCoordinate(30, double.infinity), isFalse);
      expect(DestinationMap.isValidCoordinate(90.1, 31), isFalse);
      expect(DestinationMap.isValidCoordinate(30, -180.1), isFalse);
    });
  });
}
