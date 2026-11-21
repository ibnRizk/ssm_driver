import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/parcel.dart';
import '../entities/parcel_proof.dart';

abstract class ParcelsRepository {
  /// One page of up to [limit] parcels; [page] is 1-based.
  Future<Either<Failure, ParcelsPage>> getParcels({
    ParcelListFilter filter = ParcelListFilter.active,
    required int page,
    required int limit,
  });

  /// A parcel not assigned to this Driver fails (the server answers 404).
  Future<Either<Failure, Parcel>> getParcelDetails(int parcelId);

  // Every command below carries an [idempotencyKey], reused only to retry
  // the same command after a network failure (parcels API update
  // 2026-10-20).

  /// Moves the parcel to out-for-delivery: from the warehouse, or again
  /// after a failed delivery (a retry).
  Future<Either<Failure, Parcel>> startDelivery(
    int parcelId, {
    required String idempotencyKey,
  });

  /// Completes with [proof] — only from out-for-delivery. [codCollected]
  /// must be true for a cash parcel whose cash the Driver received; the
  /// server owns the amount.
  Future<Either<Failure, Parcel>> completeParcel(
    int parcelId, {
    required ParcelProof proof,
    required bool codCollected,
    required String idempotencyKey,
  });

  /// Hands a [Parcel.awaitingReturn] parcel back to the warehouse, with the
  /// Driver's optional [notes].
  Future<Either<Failure, Parcel>> returnToWarehouse(
    int parcelId, {
    required String idempotencyKey,
    String? notes,
  });
}
