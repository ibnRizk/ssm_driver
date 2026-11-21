import '../../../../core/api/api_endpoints.dart';
import '../../../../core/api/dio_consumer.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/json_readers.dart';
import '../../domain/entities/parcel.dart';
import '../../domain/entities/parcel_proof.dart';
import '../models/parcel_model.dart';

/// Raw Driver parcel API calls (API docs §13). Throws [AppException]s
/// (mapped by [DioConsumer], including the `{"errors": [...]}` envelope);
/// the repository turns them into failures.
class ParcelsRemoteDataSource {
  final DioConsumer _consumer;

  const ParcelsRemoteDataSource(this._consumer);

  /// Paginated: `{"data": [...], "total_size", "limit", "offset"}`.
  ///
  /// `offset` is the 1-based *page number*, not an item index: the
  /// documented first-page answer is `"offset": 1` with every item present.
  Future<ParcelsPage> getParcels({
    ParcelListFilter filter = ParcelListFilter.active,
    required int page,
    required int limit,
  }) async {
    final dynamic body = await _consumer.get(
      ApiEndpoints.parcels,
      queryParameters: <String, dynamic>{
        'status': filter.apiValue,
        'limit': limit,
        'offset': page,
      },
    );
    if (body is! Map<String, dynamic>) throw const ServerException();

    final dynamic data = body['data'];
    if (data is! List) throw const ServerException();
    final List<ParcelModel> parcels = <ParcelModel>[
      for (final dynamic item in data)
        if (item is Map<String, dynamic>) ParcelModel.fromJson(item),
    ];
    return ParcelsPage(
      parcels: parcels,
      totalSize: readInt(body['total_size'], fallback: parcels.length),
    );
  }

  Future<ParcelModel> getParcelDetails(int parcelId) async =>
      _parcelOf(await _consumer.get(ApiEndpoints.parcelDetails(parcelId)));

  /// Every Driver mutation carries a fresh `Idempotency-Key` (parcels API
  /// update 2026-10-20), reused only to retry the same command.
  static const String idempotencyHeader = 'Idempotency-Key';

  /// From `ARRIVED_AT_WAREHOUSE`, or as a retry from `FAILED_DELIVERY`;
  /// answers `OUT_FOR_DELIVERY`.
  Future<ParcelModel> startDelivery(
    int parcelId, {
    required String idempotencyKey,
  }) async => _parcelOf(
    await _consumer.post(
      ApiEndpoints.startParcelDelivery(parcelId),
      headers: <String, dynamic>{idempotencyHeader: idempotencyKey},
    ),
  );

  /// The note sent when the Driver gives none; the admin reads it.
  static const String defaultReturnNote = 'Returning after failed delivery';

  /// `POST /delivery-man/parcels/{id}/return-to-warehouse` with
  /// `{"notes": …}` and an `Idempotency-Key` (parcels API update 2026-10-20
  /// §3). Allowed only from `FAILED_DELIVERY`; the parcel becomes
  /// `RETURNED_TO_WAREHOUSE`. The answer's shape isn't documented, so the
  /// parcel is taken from `{"data": {...}}` when sent, else re-read.
  Future<ParcelModel> returnToWarehouse(
    int parcelId, {
    required String idempotencyKey,
    String? notes,
  }) async {
    final String note = notes?.trim() ?? '';
    final dynamic body = await _consumer.post(
      ApiEndpoints.returnParcelToWarehouse(parcelId),
      body: <String, dynamic>{
        'notes': note.isEmpty ? defaultReturnNote : note,
      },
      headers: <String, dynamic>{idempotencyHeader: idempotencyKey},
    );
    final dynamic data = body is Map<String, dynamic> ? body['data'] : null;
    if (data is Map<String, dynamic> && data['parcel_status'] is String) {
      return ParcelModel.fromJson(data);
    }
    return getParcelDetails(parcelId);
  }

  Future<ParcelModel> completeParcel(
    int parcelId, {
    required ParcelProof proof,
    required bool codCollected,
    required String idempotencyKey,
  }) async => _parcelOf(
    await _consumer.post(
      ApiEndpoints.completeParcel(parcelId),
      headers: <String, dynamic>{idempotencyHeader: idempotencyKey},
      body: <String, dynamic>{
        ...switch (proof) {
          ParcelOtpProof(:final String otp) => <String, dynamic>{
            'proof_type': 'OTP',
            'otp': otp,
          },
          ParcelLocationProof(:final location) => <String, dynamic>{
            'proof_type': 'LOCATION_TIME',
            'latitude': location.latitude,
            'longitude': location.longitude,
          },
        },
        // Only a cash parcel records a collection; prepaid never sends it.
        if (codCollected) 'cod_collected': true,
      },
    ),
  );

  /// Every single-parcel answer wraps the parcel: `{"data": {...}}`.
  ParcelModel _parcelOf(dynamic body) {
    if (body is! Map<String, dynamic>) throw const ServerException();
    final dynamic data = body['data'];
    if (data is! Map<String, dynamic>) throw const ServerException();
    return ParcelModel.fromJson(data);
  }
}
