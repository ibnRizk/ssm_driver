import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/services/push/push_hint.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/current_work.dart';
import '../../domain/entities/work_transition.dart';
import '../../domain/repositories/orders_repository.dart';
import 'current_work_state.dart';

/// Holds the Driver's active order — the single source of truth for it.
///
/// Provided app-wide (owned by `app.dart`, which resets it on sign-out), so the Orders tab and the whole
/// delivery flow share one instance: an order accepted or completed from the
/// Home tab shows up (or disappears) on the Orders tab too.
///
/// An order push in [pushHints] (a cancel, a reassignment) re-reads the
/// order; screens still load it themselves, so a missed push costs nothing.
///
/// While an order is loaded it is also re-read every [watchInterval] (and
/// on [refreshIfActive], e.g. when the app resumes): an admin closing an
/// overdue trip notifies the customer and merchant, not the Driver (audit
/// 2026-11 §3.7), so without a push this is how the app finds out.
class CurrentWorkCubit extends Cubit<CurrentWorkState> {
  final OrdersRepository _repository;

  /// `null` turns the background re-read off.
  final Duration? watchInterval;

  StreamSubscription<PushHint>? _pushSubscription;
  Timer? _watch;

  /// Bumped by every change the app makes itself (a confirmed transition, a
  /// sign-out, a fresh load). A read that started before one is stale: it
  /// must not undo it — e.g. a background check landing after the Driver's
  /// own delivery must not report the order as closed by the admin.
  int _epoch = 0;

  CurrentWorkCubit(
    this._repository, {
    Stream<PushHint>? pushHints,
    this.watchInterval,
  }) : super(const CurrentWorkInitial()) {
    _pushSubscription = pushHints
        ?.where((PushHint hint) => hint.concerns(PushTarget.order))
        .listen((_) {
          // Initial = signed out or never loaded: nothing on screen to
          // refresh, and a signed-out request would only 401.
          if (state is! CurrentWorkInitial) loadCurrentWork();
        });
  }

  /// By default the current content stays on screen until the new result
  /// arrives (pull-to-refresh). Pass `keepContent: false` when that content
  /// may be stale — a new session, or right after accepting an offer — so a
  /// loading state shows instead of a previous order or "no order".
  ///
  /// A refresh that keeps content and finds the shown order gone reports it
  /// as [CurrentWorkEmpty.closedRemotely]. `keepContent: false` callers made
  /// the change themselves (accepted, released), so theirs is a plain empty.
  Future<void> loadCurrentWork({bool keepContent = true}) =>
      _load(keepContent: keepContent, quiet: false);

  /// Re-reads the order only while one is on screen; a failed read keeps it
  /// there. For background checks: app resume, and the [watchInterval].
  Future<void> refreshIfActive() async {
    if (state is! CurrentWorkLoaded) return;
    await _load(keepContent: true, quiet: true);
  }

  Future<void> _load({required bool keepContent, required bool quiet}) async {
    final CurrentWorkState before = state;
    final int? shownOrderId = keepContent && before is CurrentWorkLoaded
        ? before.work.orderId
        : null;
    final int epoch = keepContent ? _epoch : ++_epoch;
    if (!keepContent ||
        (before is! CurrentWorkLoaded && before is! CurrentWorkEmpty)) {
      emit(const CurrentWorkLoading());
    }
    final result = await _repository.getCurrentWork();
    if (isClosed || epoch != _epoch) return;
    result.fold(
      (Failure f) {
        // A background check that failed proves nothing about the order.
        if (quiet && state is CurrentWorkLoaded) return;
        emit(CurrentWorkError(f.message ?? Strings.somethingWentWrong));
      },
      (CurrentWork? work) {
        if (work != null) {
          emit(CurrentWorkLoaded(work));
          return;
        }
        // Only the order still on screen can have been closed remotely.
        final CurrentWorkState now = state;
        final bool stillShown =
            now is CurrentWorkLoaded && now.work.orderId == shownOrderId;
        emit(CurrentWorkEmpty(closedOrderId: stillShown ? shownOrderId : null));
      },
    );
  }

  /// Drops the signed-out Driver's order from memory (logout / 401).
  void reset() {
    _epoch++;
    emit(const CurrentWorkInitial());
  }

  /// Applies a lifecycle command's server answer without another round
  /// trip. A delivered order leaves the Driver with no active work; anything
  /// that doesn't match the loaded order is re-read instead of guessed.
  Future<void> applyTransition(WorkTransition transition) async {
    final CurrentWorkState current = state;
    if (transition.status == WorkStatus.delivered) {
      _epoch++;
      emit(const CurrentWorkEmpty());
    } else if (transition.status != null &&
        current is CurrentWorkLoaded &&
        current.work.orderId == transition.orderId) {
      _epoch++;
      emit(
        CurrentWorkLoaded(
          current.work.withStatus(transition.status, transition.statusVersion),
        ),
      );
    } else {
      await loadCurrentWork();
    }
  }

  /// Watches exactly while an order is loaded.
  @override
  void onChange(Change<CurrentWorkState> change) {
    super.onChange(change);
    final Duration? interval = watchInterval;
    if (interval == null) return;
    if (change.nextState is CurrentWorkLoaded) {
      _watch ??= Timer.periodic(interval, (_) => refreshIfActive());
    } else if (change.nextState is! CurrentWorkLoading) {
      // Loading is a refresh in between; anything else ends the trip view.
      _stopWatching();
    }
  }

  void _stopWatching() {
    _watch?.cancel();
    _watch = null;
  }

  @override
  Future<void> close() {
    _stopWatching();
    _pushSubscription?.cancel();
    return super.close();
  }
}
