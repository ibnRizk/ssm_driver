import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/services/ringtone/ringtone_service.dart';
import '../../domain/entities/c2c_parcel.dart';
import '../../domain/repositories/c2c_parcels_repository.dart';

enum C2cOfferAlertState {
  /// Ringing until the Driver answers, the offer expires, or the sheet goes.
  ringing,

  /// The Driver tapped accept; its answer decides what happens next.
  silenced,

  /// [C2cParcel.expiresAt] passed before the Driver answered.
  expired,

  /// The offer left the Driver's offers feed while ringing — the server's
  /// sweep moved it on, or another Driver took it (audit 2026-11 §3.8).
  withdrawn,
}

/// Rings for one C2C offer sheet and ends it when the offer lapses.
///
/// The server sends no "later": an unanswered offer is swept to the next
/// Driver every 15 s. So while ringing it also re-reads the offers feed every
/// [livenessInterval], and ends as [C2cOfferAlertState.withdrawn] once the
/// offer is gone — even when the offer carried no `expires_at`.
///
/// The ringtone stops on [silence], on expiry or withdrawal, and when the
/// cubit closes — whichever comes first — so dismissing the sheet always
/// silences it.
class C2cOfferAlertCubit extends Cubit<C2cOfferAlertState> {
  final RingtoneService _ringtone;
  final C2cParcelsRepository? _repository;
  final Duration livenessInterval;
  final DateTime Function() _now;

  Timer? _expiry;
  Timer? _liveness;
  C2cParcel? _offer;
  bool _ringing = false;

  /// Without [repository] the offer only ends on its own expiry.
  C2cOfferAlertCubit(
    this._ringtone, {
    C2cParcelsRepository? repository,
    this.livenessInterval = const Duration(seconds: 5),
    DateTime Function() now = DateTime.now,
  }) : _repository = repository,
       _now = now,
       super(C2cOfferAlertState.ringing);

  /// Starts ringing for [offer], and schedules its expiry when it has one.
  void start(C2cParcel offer) {
    _offer = offer;
    final DateTime? expiresAt = offer.expiresAt;
    final Duration? left = expiresAt?.difference(_now());
    if (left != null && left <= Duration.zero) {
      emit(C2cOfferAlertState.expired);
      return;
    }
    if (left != null) _expiry = Timer(left, _expire);
    if (_repository != null) {
      _liveness = Timer.periodic(livenessInterval, (_) => checkStillOffered());
    }
    _ringing = true;
    unawaited(_ringtone.play());
  }

  /// The Driver answered: quiet now, not when the server replies. The expiry
  /// is dropped too — an accept already on its way decides the outcome.
  void silence() {
    if (state != C2cOfferAlertState.ringing) return;
    _stop();
    emit(C2cOfferAlertState.silenced);
  }

  /// Ends the alert as withdrawn when the offers feed no longer lists the
  /// offer. A failed read proves nothing, so it keeps ringing.
  Future<void> checkStillOffered() async {
    final C2cParcelsRepository? repository = _repository;
    final C2cParcel? offer = _offer;
    if (repository == null || offer == null) return;
    if (state != C2cOfferAlertState.ringing) return;

    final Either<Failure, List<C2cParcel>> result = await repository
        .getOffers();
    // Closed, or answered/expired while the read was out.
    if (isClosed || state != C2cOfferAlertState.ringing) return;
    final List<C2cParcel>? offers = result.fold((_) => null, (o) => o);
    if (offers == null) return;
    final bool stillOffered = offers.any(
      (C2cParcel o) =>
          o.id == offer.id ||
          (offer.offerId != null && o.offerId == offer.offerId),
    );
    if (stillOffered) return;
    _stop();
    emit(C2cOfferAlertState.withdrawn);
  }

  void _expire() {
    if (isClosed || state != C2cOfferAlertState.ringing) return;
    _stop();
    emit(C2cOfferAlertState.expired);
  }

  void _stop() {
    _expiry?.cancel();
    _expiry = null;
    _liveness?.cancel();
    _liveness = null;
    if (!_ringing) return;
    _ringing = false;
    unawaited(_ringtone.stop());
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
