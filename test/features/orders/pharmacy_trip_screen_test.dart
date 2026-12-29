import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ssm_driver/core/error/failures.dart';
import 'package:ssm_driver/core/theme/app_colors.dart';
import 'package:ssm_driver/core/theme/app_theme.dart';
import 'package:ssm_driver/features/orders/data/models/current_work_model.dart';
import 'package:ssm_driver/features/orders/domain/entities/current_work.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/current_work_cubit.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/order_lifecycle_cubit.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/prescription_cubit.dart';
import 'package:ssm_driver/features/orders/presentation/screens/navigate_to_store_screen.dart';
import 'package:ssm_driver/features/orders/presentation/screens/order_trip_screen.dart';
import 'package:ssm_driver/features/orders/presentation/screens/pickup_confirmation_screen.dart';
import 'package:ssm_driver/injection_container.dart';

import '../../helpers/fake_location_service.dart';
import '../../helpers/key_localizations.dart';
import 'orders_test_fakes.dart';

void main() {
  useKeyLocalizations();

  late FakeOrdersRepository repository;
  late CurrentWorkCubit currentWork;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    ServiceLocator.injectAppColors(AppColors.light);
  });
  tearDownAll(() => ServiceLocator.instance.unregister<AppColors>());

  setUp(() {
    repository = FakeOrdersRepository();
    currentWork = CurrentWorkCubit(repository);
    ServiceLocator.instance
      ..registerFactory<PrescriptionCubit>(() => PrescriptionCubit(repository))
      ..registerFactory<OrderLifecycleCubit>(
        () => OrderLifecycleCubit(repository, FakeLocationService()),
      );
  });
  tearDown(() async {
    ServiceLocator.instance
      ..unregister<PrescriptionCubit>()
      ..unregister<OrderLifecycleCubit>();
    await currentWork.close();
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required bool pharmacy,
  }) async {
    // Wide: raw translation keys are longer than the real titles.
    tester.view.physicalSize = const Size(800, 1600) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    repository.result = Right<Failure, CurrentWork?>(
      CurrentWorkModel.fromJson(
        currentWorkJson()
          ..['order_note'] = 'the note'
          ..['pharmacy_request'] = pharmacy ? pharmacyRequestJson() : null,
      ),
    );
    await currentWork.loadCurrentWork();
    await tester.pumpWidget(
      BlocProvider<CurrentWorkCubit>.value(
        value: currentWork,
        child: ScreenUtilInit(
          designSize: const Size(800, 1600),
          builder: (_, __) => MaterialApp(theme: appTheme, home: screen),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('the trip shows the request instead of the legacy note', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const OrderTripScreen(), pharmacy: true);

    expect(find.text('pharmacy_order_title'), findsOneWidget);
    expect(find.text('pharmacy_cod_note'), findsOneWidget);
    expect(find.textContaining('the note'), findsNothing);
  });

  testWidgets('an ordinary trip keeps its note', (WidgetTester tester) async {
    await pumpScreen(tester, const OrderTripScreen(), pharmacy: false);

    expect(find.text('pharmacy_order_title'), findsNothing);
    expect(find.text('order_cod_cash_note'), findsOneWidget);
    expect(find.textContaining('the note'), findsOneWidget);
  });

  testWidgets('navigation offers a pharmacy search, not directions', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const NavigateToStoreScreen(), pharmacy: true);

    expect(find.text('pharmacy_find_button'), findsOneWidget);
    expect(find.text('pharmacy_map_note'), findsOneWidget);
    expect(find.text('order_open_google_maps_button'), findsNothing);
  });

  testWidgets('pickup checks the purchase, not a sealed bag', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const PickupConfirmationScreen(), pharmacy: true);

    expect(find.text('pharmacy_verify_invoice'), findsOneWidget);
    expect(find.text('pharmacy_cod_note'), findsOneWidget);
    expect(find.text('order_verify_sealed_condition'), findsNothing);
  });
}
