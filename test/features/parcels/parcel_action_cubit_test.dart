import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_driver/core/error/failures.dart';
import 'package:ssm_driver/core/services/location/location_failure.dart';
import 'package:ssm_driver/core/services/location/device_location.dart';
import 'package:ssm_driver/features/parcels/data/models/parcel_model.dart';
import 'package:ssm_driver/features/parcels/domain/entities/parcel.dart';
import 'package:ssm_driver/features/parcels/domain/entities/parcel_proof.dart';
import 'package:ssm_driver/features/parcels/presentation/cubit/parcel_action_cubit.dart';
import 'package:ssm_driver/features/parcels/presentation/cubit/parcel_action_state.dart';

import '../../helpers/fake_location_service.dart';
import '../../helpers/key_localizations.dart';
import 'parcels_test_fakes.dart';

String Function() _sequentialKeys() {
  int next = 0;
  return () => 'key-${++next}';
}

void main() {
  useKeyLocalizations();

  late FakeParcelsRepository repository;
  late FakeLocationService location;
  late ParcelActionCubit cubit;

  setUp(() {
    repository = FakeParcelsRepository();
    location = FakeLocationService();
    cubit = ParcelActionCubit(repository, location);
  });

  tearDown(() => cubit.close());

  test('start delivery shows progress, then the updated parcel', () async {
    repository.parcelResult = const Right<Failure, Parcel>(startedParcel);
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<ParcelActionState>[
        const ParcelActionInProgress(ParcelAction.startDelivery),
        const ParcelActionSuccess(ParcelAction.startDelivery, startedParcel),
      ]),
    );

    await cubit.startDelivery(sampleParcel);
    await expectation;
  });

  group('return to warehouse', () {
    late ParcelActionCubit keyed;

    setUp(
      () => keyed = ParcelActionCubit(
        repository,
        location,
        newIdempotencyKey: _sequentialKeys(),
      ),
    );

    tearDown(() => keyed.close());

    test('sends a fresh Idempotency-Key and the notes', () async {
      await keyed.returnToWarehouse(sampleParcel, notes: 'No answer');

      expect(repository.returnKeys, <String>['key-1']);
      expect(repository.lastReturnNotes, 'No answer');
    });

    test('a retry after a network failure reuses the key', () async {
      repository.parcelResult = const Left<Failure, Parcel>(
        NetworkFailure(message: 'offline'),
      );
      await keyed.returnToWarehouse(sampleParcel);
      repository.parcelResult = const Right<Failure, Parcel>(sampleParcel);

      await keyed.returnToWarehouse(sampleParcel);

      expect(repository.returnKeys, <String>['key-1', 'key-1']);
    });

    test('a definitive answer drops the key for the next return', () async {
      repository.parcelResult = const Left<Failure, Parcel>(
        ServerFailure(message: 'Not failed.', statusCode: 422),
      );
      await keyed.returnToWarehouse(sampleParcel);
      repository.parcelResult = const Right<Failure, Parcel>(sampleParcel);

      await keyed.returnToWarehouse(sampleParcel);

      expect(repository.returnKeys, <String>['key-1', 'key-2']);
    });

    test('start delivery and complete each carry their own key', () async {
      await keyed.startDelivery(sampleParcel);
      await keyed.completeWithOtp(
        sampleParcel,
        '123456',
        cashCollected: true,
      );

      expect(repository.startKeys, <String>['key-1']);
      expect(repository.completeKeys, <String>['key-2']);
    });

    test('a start-delivery retry after a network failure replays the key', () async {
      repository.parcelResult = const Left<Failure, Parcel>(
        NetworkFailure(message: 'offline'),
      );
      await keyed.startDelivery(sampleParcel);
      repository.parcelResult = const Right<Failure, Parcel>(startedParcel);

      await keyed.startDelivery(sampleParcel);

      expect(repository.startKeys, <String>['key-1', 'key-1']);
    });

    test('a corrected OTP is a new command with a new key', () async {
      repository.parcelResult = const Left<Failure, Parcel>(
        NetworkFailure(message: 'offline'),
      );
      await keyed.completeWithOtp(sampleParcel, '111111', cashCollected: true);
      await keyed.completeWithOtp(sampleParcel, '222222', cashCollected: true);

      expect(repository.completeKeys, <String>['key-1', 'key-2']);
    });

    test('a location retry resends the same fix under the same key', () async {
      repository.parcelResult = const Left<Failure, Parcel>(
        NetworkFailure(message: 'offline'),
      );
      await keyed.completeWithLocation(sampleParcel, cashCollected: true);
      repository.parcelResult = const Right<Failure, Parcel>(sampleParcel);

      await keyed.completeWithLocation(sampleParcel, cashCollected: true);

      expect(repository.completeKeys, <String>['key-1', 'key-1']);
      // The retry is a replay: no second fix, so the body can't differ.
      expect(location.calls, 1);
    });
  });

  group('retry delivery after a failed delivery', () {
    const ParcelModel failed = ParcelModel(
      id: 2,
      trackingNumber: 'FX-COD-1',
      status: ParcelStatus.failedDelivery,
      recipientName: 'Sara Customer',
      recipientPhone: '+966574577391',
      deliveryAddress: 'Al Malaz, Riyadh',
      latitude: 24.7,
      longitude: 46.7,
      shippingCompanyName: 'Fixture Shipping Co',
      customerNotes: null,
      isCashOnDelivery: true,
      codAmount: '75.50',
    );

    test('sends start-delivery and lands out for delivery', () async {
      repository.parcelResult = const Right<Failure, Parcel>(startedParcel);

      await cubit.startDelivery(failed);

      expect(repository.startCalls, 1);
      expect(
        cubit.state,
        const ParcelActionSuccess(ParcelAction.startDelivery, startedParcel),
      );
      expect(
        (cubit.state as ParcelActionSuccess).parcel.isOutForDelivery,
        isTrue,
      );
    });
  });

  test('return to warehouse shows progress, then the returned parcel', () async {
    const ParcelModel failed = ParcelModel(
      id: 2,
      trackingNumber: 'FX-COD-1',
      status: ParcelStatus.failedDelivery,
      recipientName: 'Sara Customer',
      recipientPhone: '+966574577391',
      deliveryAddress: 'Al Malaz, Riyadh',
      latitude: 24.7,
      longitude: 46.7,
      shippingCompanyName: 'Fixture Shipping Co',
      customerNotes: null,
      isCashOnDelivery: true,
      codAmount: '75.50',
    );
    const ParcelModel returned = ParcelModel(
      id: 2,
      trackingNumber: 'FX-COD-1',
      status: ParcelStatus.returnedToWarehouse,
      recipientName: 'Sara Customer',
      recipientPhone: '+966574577391',
      deliveryAddress: 'Al Malaz, Riyadh',
      latitude: 24.7,
      longitude: 46.7,
      shippingCompanyName: 'Fixture Shipping Co',
      customerNotes: null,
      isCashOnDelivery: true,
      codAmount: '75.50',
    );
    repository.parcelResult = const Right<Failure, Parcel>(returned);
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<ParcelActionState>[
        const ParcelActionInProgress(ParcelAction.returnToWarehouse),
        const ParcelActionSuccess(ParcelAction.returnToWarehouse, returned),
      ]),
    );

    await cubit.returnToWarehouse(failed);
    await expectation;
    expect(repository.returnCalls, 1);
  });

  test('a server rejection asks for a refresh', () async {
    repository.parcelResult = const Left<Failure, Parcel>(
      ServerFailure(message: 'Parcel already delivered.'),
    );

    await cubit.startDelivery(sampleParcel);

    expect(
      cubit.state,
      const ParcelActionFailure(
        ParcelAction.startDelivery,
        'Parcel already delivered.',
        shouldRefresh: true,
      ),
    );
  });

  test('a network failure does not ask for a refresh', () async {
    repository.parcelResult = const Left<Failure, Parcel>(
      NetworkFailure(message: 'offline'),
    );

    await cubit.startDelivery(sampleParcel);

    expect((cubit.state as ParcelActionFailure).shouldRefresh, isFalse);
  });

  test('an incomplete OTP is rejected without calling the server', () async {
    await cubit.completeWithOtp(sampleParcel, '123', cashCollected: true);

    expect(repository.completeCalls, 0);
    expect(cubit.state, isA<ParcelActionFailure>());
  });

  test('a six-digit OTP is sent as an OTP proof', () async {
    await cubit.completeWithOtp(sampleParcel, '123456', cashCollected: true);

    expect((repository.lastProof as ParcelOtpProof?)?.otp, '123456');
  });

  test('a COD parcel is completed with the cash collected', () async {
    await cubit.completeWithOtp(sampleParcel, '123456', cashCollected: true);

    expect(repository.lastCodCollected, isTrue);
  });

  test('an unconfirmed COD parcel is refused without calling the server', () async {
    await cubit.completeWithOtp(sampleParcel, '123456');

    expect(repository.completeCalls, 0);
    expect(
      cubit.state,
      const ParcelActionFailure(
        ParcelAction.complete,
        'parcel_cod_confirm_required',
        shouldRefresh: false,
      ),
    );
  });

  test('an unconfirmed COD parcel never asks for a location fix', () async {
    await cubit.completeWithLocation(sampleParcel);

    expect(location.permissionRequests, isEmpty);
    expect(repository.completeCalls, 0);
  });

  test('a prepaid parcel completes without a cash confirmation', () async {
    final Parcel prepaid = ParcelModel.fromJson(
      parcelJson(paymentType: 'PREPAID'),
    );

    await cubit.completeWithOtp(prepaid, '123456');

    expect(repository.completeCalls, 1);
    expect(repository.lastCodCollected, isFalse);
  });

  test('a prepaid parcel never reports cash, even if ticked', () async {
    final Parcel prepaid = ParcelModel.fromJson(
      parcelJson(paymentType: 'PREPAID'),
    );

    await cubit.completeWithLocation(prepaid, cashCollected: true);

    expect(repository.lastCodCollected, isFalse);
  });

  test('a wrong OTP shows the server message and allows retry', () async {
    repository.parcelResult = const Left<Failure, Parcel>(
      ServerFailure(message: 'The delivery code is incorrect.'),
    );
    await cubit.completeWithOtp(sampleParcel, '000000', cashCollected: true);
    repository.parcelResult = const Right<Failure, Parcel>(startedParcel);

    await cubit.completeWithOtp(sampleParcel, '123456', cashCollected: true);

    expect(repository.completeCalls, 2);
    expect((repository.lastProof as ParcelOtpProof?)?.otp, '123456');
  });

  test('after a wrong OTP the location proof is still accepted', () async {
    repository.parcelResult = const Left<Failure, Parcel>(
      ServerFailure(message: 'The delivery code is incorrect.'),
    );
    await cubit.completeWithOtp(sampleParcel, '000000', cashCollected: true);
    repository.parcelResult = const Right<Failure, Parcel>(startedParcel);

    await cubit.completeWithLocation(sampleParcel, cashCollected: true);

    expect(repository.lastProof, isA<ParcelLocationProof>());
  });

  test('location proof sends the current fix', () async {
    await cubit.completeWithLocation(sampleParcel, cashCollected: true);

    expect(
      (repository.lastProof as ParcelLocationProof?)?.location,
      sampleLocation,
    );
    expect(location.permissionRequests, <bool>[true]);
  });

  test('location proof emits one progress state then success', () async {
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<ParcelActionState>[
        const ParcelActionInProgress(ParcelAction.complete),
        const ParcelActionSuccess(ParcelAction.complete, sampleParcel),
      ]),
    );

    await cubit.completeWithLocation(sampleParcel, cashCollected: true);
    await expectation;
  });

  test('without a location fix nothing is sent', () async {
    location.result = const Left<LocationFailure, DeviceLocation>(
      LocationFailure(LocationIssue.serviceDisabled),
    );

    await cubit.completeWithLocation(sampleParcel, cashCollected: true);

    expect(repository.completeCalls, 0);
    expect(cubit.state, isA<ParcelActionFailure>());
  });
}
