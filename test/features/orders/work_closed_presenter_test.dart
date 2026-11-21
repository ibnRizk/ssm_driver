import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ssm_driver/config/routes/app_routes.dart';
import 'package:ssm_driver/core/error/failures.dart';
import 'package:ssm_driver/core/theme/app_colors.dart';
import 'package:ssm_driver/core/theme/app_theme.dart';
import 'package:ssm_driver/features/orders/domain/entities/current_work.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/current_work_cubit.dart';
import 'package:ssm_driver/features/orders/presentation/widgets/work_closed_presenter.dart';
import 'package:ssm_driver/injection_container.dart';

import '../../helpers/key_localizations.dart';
import 'orders_test_fakes.dart';

/// [KeyLocalizations] echoes keys.
const String _notice = 'order_closed_remotely';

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
  });

  tearDown(() => currentWork.close());

  /// Home, a profile tab and the trip screen, with the presenter above the
  /// navigator as `app.dart` places it. Starts on [initialLocation].
  Future<void> pumpApp(WidgetTester tester, String initialLocation) async {
    final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
    final GoRouter router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.home,
          name: AppRoutes.homeName,
          builder: (_, __) => const Scaffold(body: Text('home page')),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, __) => const Scaffold(body: Text('profile page')),
        ),
        GoRoute(
          path: AppRoutes.orderTrip,
          builder: (_, __) => const Scaffold(body: Text('trip page')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<CurrentWorkCubit>.value(
        value: currentWork,
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp.router(
            theme: appTheme,
            routerConfig: router,
            builder: (_, Widget? child) => WorkClosedPresenter(
              router: router,
              navigatorKey: navigatorKey,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The order is on screen, then a refresh finds it gone.
  Future<void> closeOrderRemotely(WidgetTester tester) async {
    await currentWork.loadCurrentWork();
    repository.result = const Right<Failure, CurrentWork?>(null);
    await currentWork.loadCurrentWork();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'an order closed mid-trip returns the Driver home with a notice',
    (WidgetTester tester) async {
      await pumpApp(tester, AppRoutes.orderTrip);
      expect(find.text('trip page'), findsOneWidget);

      await closeOrderRemotely(tester);

      expect(find.text('home page'), findsOneWidget);
      expect(find.text(_notice), findsOneWidget);
    },
  );

  testWidgets('outside the delivery flow it only shows the notice', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, AppRoutes.profile);

    await closeOrderRemotely(tester);

    expect(find.text('profile page'), findsOneWidget);
    expect(find.text(_notice), findsOneWidget);
  });

  testWidgets('coming back to the app re-checks the open trip', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, AppRoutes.orderTrip);
    await currentWork.loadCurrentWork();
    // The admin closed it while the app was in the background.
    repository.result = const Right<Failure, CurrentWork?>(null);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('home page'), findsOneWidget);
    expect(find.text(_notice), findsOneWidget);
  });

  testWidgets("the Driver's own release is not announced as closed", (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, AppRoutes.orderTrip);
    await currentWork.loadCurrentWork();
    repository.result = const Right<Failure, CurrentWork?>(null);

    // The Driver's own release reloads without keeping content.
    await currentWork.loadCurrentWork(keepContent: false);
    await tester.pumpAndSettle();

    expect(find.text('trip page'), findsOneWidget);
    expect(find.text(_notice), findsNothing);
  });
}
