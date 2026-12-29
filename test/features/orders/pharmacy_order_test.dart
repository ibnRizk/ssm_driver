import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_driver/core/error/exceptions.dart';
import 'package:ssm_driver/core/error/failures.dart';
import 'package:ssm_driver/core/utils/values/launch_url_method.dart';
import 'package:ssm_driver/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:ssm_driver/features/orders/data/models/active_offer_model.dart';
import 'package:ssm_driver/features/orders/data/models/current_work_model.dart';
import 'package:ssm_driver/features/orders/data/models/pharmacy_request_model.dart';
import 'package:ssm_driver/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:ssm_driver/features/orders/domain/entities/current_work.dart';
import 'package:ssm_driver/features/orders/domain/entities/pharmacy_request.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/prescription_cubit.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/prescription_state.dart';
import 'package:ssm_driver/features/orders/presentation/work_status_label.dart';

import '../../helpers/key_localizations.dart';
import 'orders_test_fakes.dart';

PharmacyRequest _named(String name) => PharmacyRequest(
  id: 1,
  requestText: '',
  pharmacyName: name,
  hasPrescription: false,
);

void main() {
  useKeyLocalizations();

  group('models', () {
    test('the active offer carries the documented pharmacy request', () {
      final offer = ActiveOfferModel.fromJson(
        activeOfferJson()..['pharmacy_request'] = pharmacyRequestJson(),
      );

      expect(offer.pharmacyRequest, samplePharmacyRequest);
    });

    test('the current work carries the documented pharmacy request', () {
      final work = CurrentWorkModel.fromJson(
        currentWorkJson()..['pharmacy_request'] = pharmacyRequestJson(),
      );

      expect(work.pharmacyRequest, samplePharmacyRequest);
    });

    test('a null pharmacy_request is an ordinary order', () {
      final work = CurrentWorkModel.fromJson(
        currentWorkJson()..['pharmacy_request'] = null,
      );

      expect(work.pharmacyRequest, isNull);
    });

    test('null text fields are read as empty', () {
      final request = PharmacyRequestModel.tryParse(<String, dynamic>{
        'id': 47,
        'request_text': null,
        'pharmacy_name': null,
        'has_prescription': false,
        'prescription_url': null,
      });

      expect(
        request,
        const PharmacyRequestModel(
          id: 47,
          requestText: '',
          pharmacyName: '',
          hasPrescription: false,
        ),
      );
    });

    test('the request survives a lifecycle transition', () {
      final work = CurrentWorkModel.fromJson(
        currentWorkJson()..['pharmacy_request'] = pharmacyRequestJson(),
      );

      expect(
        work.withStatus(WorkStatus.pickedUp, 7).pharmacyRequest,
        samplePharmacyRequest,
      );
    });
  });

  group('prescription data', () {
    test('is fetched from the order endpoint', () async {
      final consumer = FakeDioConsumer(samplePng);

      final image = await OrdersRemoteDataSource(
        consumer,
      ).getPrescription(100206);

      expect(consumer.lastPath, '/delivery-man/orders/100206/prescription');
      expect(image, samplePng);
    });

    test('an empty body is a server error', () {
      expect(
        OrdersRemoteDataSource(
          FakeDioConsumer(Uint8List(0)),
        ).getPrescription(1),
        throwsA(isA<ServerException>()),
      );
    });

    test('the repository maps a 404 to a failure', () async {
      final remote = FakeOrdersRemoteDataSource()
        ..error = const ServerException(statusCode: 404);

      final result = await OrdersRepositoryImpl(remote).getPrescription(1);

      expect(result.isLeft(), isTrue);
    });
  });

  group('PrescriptionCubit', () {
    late FakeOrdersRepository repository;
    late PrescriptionCubit cubit;

    setUp(() {
      repository = FakeOrdersRepository();
      cubit = PrescriptionCubit(repository);
    });
    tearDown(() => cubit.close());

    test('loads the image of the given order', () async {
      await cubit.load(9001);

      expect(repository.prescriptionRequests, <int>[9001]);
      expect(cubit.state, PrescriptionLoaded(samplePng));
    });

    test('shows the failure message', () async {
      repository.prescriptionResult = const Left<Failure, Uint8List>(
        ServerFailure(message: 'gone'),
      );

      await cubit.load(9001);

      expect(cubit.state, const PrescriptionFailed('gone'));
    });

    test('a retry after a failure loads the image', () async {
      repository.prescriptionResult = const Left<Failure, Uint8List>(
        ServerFailure(message: 'gone'),
      );
      await cubit.load(9001);
      repository.prescriptionResult = Right<Failure, Uint8List>(samplePng);

      await cubit.load(9001);

      expect(cubit.state, PrescriptionLoaded(samplePng));
    });
  });

  group('finding the pharmacy', () {
    test('searches for the pharmacy the customer named', () {
      expect(_named('العزبي').mapsQuery, 'pharmacy_search_word العزبي');
    });

    test('searches for any pharmacy when none was named', () {
      expect(_named('').mapsQuery, 'pharmacy_search_word');
    });

    test('does not repeat the word already in the name', () {
      expect(
        _named('pharmacy_search_word X').mapsQuery,
        'pharmacy_search_word X',
      );
    });

    test('searches around the given point, escaping the name', () {
      final Uri uri = mapsSearchUri(
        query: 'A/B?c',
        latitude: 24.71,
        longitude: 46.67,
      );

      expect(uri.host, 'www.google.com');
      expect(uri.pathSegments, <String>[
        'maps',
        'search',
        'A/B?c',
        '@24.71,46.67,15z',
      ]);
      expect(uri.hasQuery, isFalse);
    });
  });
}
