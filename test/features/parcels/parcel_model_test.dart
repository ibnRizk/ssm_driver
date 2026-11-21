import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_driver/features/parcels/data/datasources/parcels_remote_data_source.dart';
import 'package:ssm_driver/features/parcels/data/models/parcel_model.dart';
import 'package:ssm_driver/features/parcels/domain/entities/parcel.dart';

import 'parcels_test_fakes.dart';

/// Answers GETs and POSTs differently.
class _ScriptedDio extends FakeDioConsumer {
  final dynamic _get;
  String? lastGetPath;

  _ScriptedDio({required dynamic post, required dynamic get})
    : _get = get,
      super(post);

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    lastGetPath = path;
    return _get;
  }
}

void main() {
  test('parses the documented parcel object', () {
    expect(ParcelModel.fromJson(parcelJson()), sampleParcel);
  });

  test('a PREPAID parcel is not cash on delivery', () {
    final ParcelModel parcel = ParcelModel.fromJson(
      parcelJson(paymentType: 'PREPAID'),
    );

    expect(parcel.isCashOnDelivery, isFalse);
  });

  test('maps each documented status', () {
    expect(
      ParcelModel.fromJson(parcelJson(status: 'OUT_FOR_DELIVERY')).status,
      ParcelStatus.outForDelivery,
    );
    expect(
      ParcelModel.fromJson(parcelJson(status: 'DELIVERED')).status,
      ParcelStatus.delivered,
    );
  });

  test('maps the failed and returned statuses (audit 2026-11 §3.7)', () {
    final ParcelModel failed = ParcelModel.fromJson(
      parcelJson(status: 'FAILED_DELIVERY'),
    );

    expect(failed.status, ParcelStatus.failedDelivery);
    expect(failed.awaitingReturn, isTrue);
    expect(failed.isOutForDelivery, isFalse);
    expect(
      ParcelModel.fromJson(parcelJson(status: 'RETURNED_TO_WAREHOUSE')).status,
      ParcelStatus.returnedToWarehouse,
    );
  });

  group('return to warehouse', () {
    late FakeDioConsumer consumer;
    late ParcelsRemoteDataSource source;

    setUp(() {
      consumer = FakeDioConsumer(<String, dynamic>{
        'data': parcelJson(status: 'RETURNED_TO_WAREHOUSE'),
      });
      source = ParcelsRemoteDataSource(consumer);
    });

    test('posts notes with the Idempotency-Key and reads the answer', () async {
      final ParcelModel parcel = await source.returnToWarehouse(
        2,
        idempotencyKey: 'key-r',
        notes: 'Recipient unreachable',
      );

      expect(consumer.lastPath, '/delivery-man/parcels/2/return-to-warehouse');
      expect(consumer.lastHeaders, <String, dynamic>{
        'Idempotency-Key': 'key-r',
      });
      expect(consumer.lastBody, <String, dynamic>{
        'notes': 'Recipient unreachable',
      });
      expect(parcel.status, ParcelStatus.returnedToWarehouse);
    });

    test('sends the default note when the Driver gave none', () async {
      await source.returnToWarehouse(2, idempotencyKey: 'key-r', notes: '  ');

      expect(consumer.lastBody, <String, dynamic>{
        'notes': ParcelsRemoteDataSource.defaultReturnNote,
      });
    });

    test('re-reads the parcel when the answer carries none', () async {
      final _ScriptedDio scripted = _ScriptedDio(
        post: <String, dynamic>{'message': 'Returned'},
        get: <String, dynamic>{
          'data': parcelJson(status: 'RETURNED_TO_WAREHOUSE'),
        },
      );

      final ParcelModel parcel = await ParcelsRemoteDataSource(
        scripted,
      ).returnToWarehouse(2, idempotencyKey: 'key-r');

      expect(scripted.lastGetPath, '/delivery-man/parcels/2');
      expect(parcel.status, ParcelStatus.returnedToWarehouse);
    });
  });

  test('an unknown status is null rather than a guess', () {
    expect(ParcelModel.fromJson(parcelJson(status: 'LOST')).status, isNull);
  });

  test('missing metadata and company fall back to empty values', () {
    final ParcelModel parcel = ParcelModel.fromJson(
      parcelJson()
        ..['metadata'] = null
        ..['shipping_company'] = null,
    );

    expect(parcel.customerNotes, isNull);
    expect(parcel.shippingCompanyName, isEmpty);
  });

  test('keeps the COD amount as the exact decimal string', () {
    expect(ParcelModel.fromJson(parcelJson()).codAmount, '75.50');
  });
}
