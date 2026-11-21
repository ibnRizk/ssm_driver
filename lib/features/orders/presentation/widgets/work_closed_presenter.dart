import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/routes/app_routes.dart';
import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/app_snack_bar.dart'
    show ToastType, showAppSnackBar;
import '../cubit/current_work_cubit.dart';
import '../cubit/current_work_state.dart';

/// App-wide: when the active order disappears server-side (cancelled, or an
/// overdue trip closed by an admin), tells the Driver and takes them out of
/// the delivery flow back to Home, so no step screen is left stranded.
///
/// The admin's close sends the Driver no push (audit 2026-11 §3.7), so the
/// order is also re-checked whenever the app comes back to the foreground —
/// alongside [CurrentWorkCubit]'s periodic check while a trip is open.
///
/// Sits in `MaterialApp.builder` like `IncomingOrderPresenter`, so it acts
/// through [router] and [navigatorKey] rather than its own context.
class WorkClosedPresenter extends StatefulWidget {
  final GoRouter router;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const WorkClosedPresenter({
    super.key,
    required this.router,
    required this.navigatorKey,
    required this.child,
  });

  /// The delivery-flow screens that only make sense with an active order.
  static const Set<String> flowPaths = <String>{
    AppRoutes.orderTrip,
    AppRoutes.navigateToStore,
    AppRoutes.pickupConfirmation,
    AppRoutes.deliveryToCustomer,
    AppRoutes.proofOfDelivery,
  };

  @override
  State<WorkClosedPresenter> createState() => _WorkClosedPresenterState();
}

class _WorkClosedPresenterState extends State<WorkClosedPresenter>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<CurrentWorkCubit>().refreshIfActive();
    }
  }

  void _onClosed() {
    final BuildContext? context = widget.navigatorKey.currentContext;
    if (context == null) return;
    showAppSnackBar(
      context: context,
      message: Strings.orderClosedRemotely,
      type: ToastType.warning,
    );
    final GoRouter router = widget.router;
    final String path = router.routerDelegate.currentConfiguration.uri.path;
    if (WorkClosedPresenter.flowPaths.contains(path)) {
      router.goNamed(AppRoutes.homeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CurrentWorkCubit, CurrentWorkState>(
      listenWhen: (_, CurrentWorkState current) =>
          current is CurrentWorkEmpty && current.closedRemotely,
      listener: (_, __) => _onClosed(),
      child: widget.child,
    );
  }
}
