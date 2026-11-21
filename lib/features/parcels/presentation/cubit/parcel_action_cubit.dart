import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/services/location/device_location.dart';
import '../../../../core/services/location/location_failure.dart';
import '../../../../core/services/location/location_service.dart';
import '../../../../core/utils/uuid.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/parcel.dart';
import '../../domain/entities/parcel_proof.dart';
import '../../domain/repositories/parcels_repository.dart';
import 'parcel_action_state.dart';

/// Sends the parcel commands: start (or retry) delivery, complete with an
/// OTP or location/time proof, and return to the warehouse after a failed
/// delivery.
///
/// Every command carries an `Idempotency-Key` (parcels API update
/// 2026-10-20): generated once per Driver action, reused only while retrying
/// that same command after a network failure, and discarded once the server
/// answers definitively — the same rule as the order commands.
class ParcelActionCubit extends Cubit<ParcelActionState> {
  final ParcelsRepository _repository;
  final LocationService _location;
  final String Function() _newIdempotencyKey;

  /// Per action, the last command whose outcome is unknown.
  final Map<ParcelAction, _PendingCommand> _pending =
      <ParcelAction, _PendingCommand>{};

  static final RegExp _otpPattern = RegExp(r'^\d{6}$');

  ParcelActionCubit(
    this._repository,
    this._location, {
    String Function() newIdempotencyKey = generateUuidV4,
  }) : _newIdempotencyKey = newIdempotencyKey,
       super(const ParcelActionIdle());

  /// From the warehouse, or again after a failed delivery (a retry).
  Future<void> startDelivery(Parcel parcel) => _run(
    ParcelAction.startDelivery,
    fingerprint: '${parcel.id}',
    send: (String key) =>
        _repository.startDelivery(parcel.id, idempotencyKey: key),
  );

  /// Brings a parcel whose delivery failed back to the warehouse, with the
  /// Driver's optional [notes].
  Future<void> returnToWarehouse(Parcel parcel, {String? notes}) => _run(
    ParcelAction.returnToWarehouse,
    fingerprint: '${parcel.id}:${notes ?? ''}',
    send: (String key) => _repository.returnToWarehouse(
      parcel.id,
      idempotencyKey: key,
      notes: notes,
    ),
  );

  /// The OTP is the six-digit code the recipient shows. A cash parcel needs
  /// [cashCollected] — the Driver's explicit confirmation that they took the
  /// cash — and is refused without it; a prepaid parcel ignores it.
  Future<void> completeWithOtp(
    Parcel parcel,
    String otp, {
    bool cashCollected = false,
  }) async {
    if (state is ParcelActionInProgress) return;
    if (_cashUnconfirmed(parcel, cashCollected)) return;
    if (!_otpPattern.hasMatch(otp)) {
      emit(
        ParcelActionFailure(
          ParcelAction.complete,
          Strings.orderOtpIncomplete,
          shouldRefresh: false,
        ),
      );
      return;
    }
    final bool codCollected = parcel.isCashOnDelivery && cashCollected;
    await _run(
      ParcelAction.complete,
      // A corrected OTP is a different command, so it gets a fresh key.
      fingerprint: '${parcel.id}:otp:$otp:$codCollected',
      send: (String key) => _repository.completeParcel(
        parcel.id,
        proof: ParcelOtpProof(otp),
        codCollected: codCollected,
        idempotencyKey: key,
      ),
    );
  }

  /// Completes with the device's current position as proof — the
  /// alternative when the recipient can't give the OTP. Same [cashCollected]
  /// rule as [completeWithOtp].
  ///
  /// A retry after a network failure resends the exact same fix under the
  /// same key; only a fresh attempt takes a new one.
  Future<void> completeWithLocation(
    Parcel parcel, {
    bool cashCollected = false,
  }) async {
    if (state is ParcelActionInProgress) return;
    if (_cashUnconfirmed(parcel, cashCollected)) return;
    emit(const ParcelActionInProgress(ParcelAction.complete));

    final bool codCollected = parcel.isCashOnDelivery && cashCollected;
    final String fingerprint = '${parcel.id}:location:$codCollected';
    final _PendingCommand? pending = _pending[ParcelAction.complete];
    DeviceLocation? location = pending?.fingerprint == fingerprint
        ? pending?.location
        : null;
    if (location == null) {
      final Either<LocationFailure, DeviceLocation> fix = await _location
          .currentLocation(requestPermission: true);
      if (isClosed) return;
      location = fix.fold((LocationFailure f) {
        emit(
          ParcelActionFailure(
            ParcelAction.complete,
            f.message,
            shouldRefresh: false,
          ),
        );
        return null;
      }, (DeviceLocation l) => l);
      if (location == null) return;
    }

    final DeviceLocation proof = location;
    await _send(
      ParcelAction.complete,
      fingerprint: fingerprint,
      location: proof,
      send: (String key) => _repository.completeParcel(
        parcel.id,
        proof: ParcelLocationProof(proof),
        codCollected: codCollected,
        idempotencyKey: key,
      ),
    );
  }

  /// Refuses a cash parcel whose cash the Driver hasn't confirmed, before
  /// anything is sent — the server would otherwise record no collection.
  bool _cashUnconfirmed(Parcel parcel, bool cashCollected) {
    if (!parcel.isCashOnDelivery || cashCollected) return false;
    emit(
      ParcelActionFailure(
        ParcelAction.complete,
        Strings.parcelCodConfirmRequired,
        shouldRefresh: false,
      ),
    );
    return true;
  }

  Future<void> _run(
    ParcelAction action, {
    required String fingerprint,
    required Future<Either<Failure, Parcel>> Function(String key) send,
  }) async {
    if (state is ParcelActionInProgress) return;
    emit(ParcelActionInProgress(action));
    await _send(action, fingerprint: fingerprint, send: send);
  }

  /// Picks the key (reused only for a retry of the identical command),
  /// sends, and emits the outcome.
  Future<void> _send(
    ParcelAction action, {
    required String fingerprint,
    required Future<Either<Failure, Parcel>> Function(String key) send,
    DeviceLocation? location,
  }) async {
    final _PendingCommand? pending = _pending[action];
    final String key = pending != null && pending.fingerprint == fingerprint
        ? pending.key
        : _newIdempotencyKey();
    _pending[action] = _PendingCommand(
      key: key,
      fingerprint: fingerprint,
      location: location,
    );

    final Either<Failure, Parcel> result = await send(key);
    if (isClosed) return;
    result.fold(
      (Failure f) {
        // Only a network failure leaves the outcome unknown; keep its key so
        // the retry is a safe replay. Anything else is definitive.
        final bool outcomeUnknown = f is NetworkFailure;
        if (!outcomeUnknown) _pending.remove(action);
        emit(
          ParcelActionFailure(
            action,
            f.message ?? Strings.somethingWentWrong,
            shouldRefresh: !outcomeUnknown,
          ),
        );
      },
      (Parcel parcel) {
        _pending.remove(action);
        emit(ParcelActionSuccess(action, parcel));
      },
    );
  }
}

class _PendingCommand {
  final String key;
  final String fingerprint;

  /// The proof sent with a location completion, resent as-is on retry.
  final DeviceLocation? location;

  const _PendingCommand({
    required this.key,
    required this.fingerprint,
    this.location,
  });
}
