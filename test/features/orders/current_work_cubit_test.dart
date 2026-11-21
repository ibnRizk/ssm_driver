import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_driver/core/error/failures.dart';
import 'package:ssm_driver/features/orders/domain/entities/current_work.dart';
import 'package:ssm_driver/features/orders/domain/entities/work_transition.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/current_work_cubit.dart';
import 'package:ssm_driver/features/orders/presentation/cubit/current_work_state.dart';

import 'orders_test_fakes.dart';

void main() {
  late FakeOrdersRepository repository;
  late CurrentWorkCubit cubit;

  setUp(() {
    repository = FakeOrdersRepository();
    cubit = CurrentWorkCubit(repository);
  });

  tearDown(() => cubit.close());

  test('first load emits loading then the active order', () async {
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<CurrentWorkState>[
        const CurrentWorkLoading(),
        const CurrentWorkLoaded(sampleWork),
      ]),
    );

    await cubit.loadCurrentWork();
    await expectation;
  });

  test('no active order emits the empty state', () async {
    repository.result = const Right<Failure, CurrentWork?>(null);

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<CurrentWorkState>[
        const CurrentWorkLoading(),
        const CurrentWorkEmpty(),
      ]),
    );

    await cubit.loadCurrentWork();
    await expectation;
  });

  test('refreshing loaded content skips the loading state', () async {
    await cubit.loadCurrentWork();
    repository.result = const Right<Failure, CurrentWork?>(null);

    final expectation = expectLater(
      cubit.stream,
      emits(isA<CurrentWorkEmpty>()),
    );

    await cubit.loadCurrentWork();
    await expectation;
  });

  group('background check while a trip is open (no admin push, §3.7)', () {
    test('re-reads every interval and reports the admin close', () {
      fakeAsync((FakeAsync async) {
        final CurrentWorkCubit watched = CurrentWorkCubit(
          repository,
          watchInterval: const Duration(seconds: 60),
        );
        watched.loadCurrentWork();
        async.flushMicrotasks();
        final int readsAfterLoad = repository.currentWorkCalls;

        async.elapse(const Duration(seconds: 60));
        expect(repository.currentWorkCalls, readsAfterLoad + 1);
        expect(watched.state, const CurrentWorkLoaded(sampleWork));

        repository.result = const Right<Failure, CurrentWork?>(null);
        async.elapse(const Duration(seconds: 60));
        expect(
          watched.state,
          CurrentWorkEmpty(closedOrderId: sampleWork.orderId),
        );

        // No order on screen, so nothing more to watch.
        async.elapse(const Duration(minutes: 5));
        expect(repository.currentWorkCalls, readsAfterLoad + 2);
        watched.close();
      });
    });

    test('never polls without an order on screen', () {
      fakeAsync((FakeAsync async) {
        repository.result = const Right<Failure, CurrentWork?>(null);
        final CurrentWorkCubit watched = CurrentWorkCubit(
          repository,
          watchInterval: const Duration(seconds: 60),
        );
        watched.loadCurrentWork();

        async.elapse(const Duration(minutes: 5));

        expect(repository.currentWorkCalls, 1);
        watched.close();
      });
    });

    test('a failed background check keeps the trip on screen', () async {
      await cubit.loadCurrentWork();
      repository.result = const Left<Failure, CurrentWork?>(
        NetworkFailure(message: 'offline'),
      );

      await cubit.refreshIfActive();

      expect(cubit.state, const CurrentWorkLoaded(sampleWork));
    });

    test('refreshIfActive does nothing without an order', () async {
      repository.result = const Right<Failure, CurrentWork?>(null);
      await cubit.loadCurrentWork();
      final int reads = repository.currentWorkCalls;

      await cubit.refreshIfActive();

      expect(repository.currentWorkCalls, reads);
    });
  });

  group('an active order gone on refresh (admin close, audit §3.7)', () {
    test('is reported as closed remotely, naming the order', () async {
      await cubit.loadCurrentWork();
      repository.result = const Right<Failure, CurrentWork?>(null);

      await cubit.loadCurrentWork();

      expect(cubit.state, CurrentWorkEmpty(closedOrderId: sampleWork.orderId));
      expect((cubit.state as CurrentWorkEmpty).closedRemotely, isTrue);
    });

    test('is a plain empty when the caller expected the change', () async {
      await cubit.loadCurrentWork();
      repository.result = const Right<Failure, CurrentWork?>(null);

      // e.g. right after the Driver released the order themselves.
      await cubit.loadCurrentWork(keepContent: false);

      expect(cubit.state, const CurrentWorkEmpty());
    });

    test('is a plain empty when nothing was on screen', () async {
      repository.result = const Right<Failure, CurrentWork?>(null);

      await cubit.loadCurrentWork();
      await cubit.loadCurrentWork();

      expect((cubit.state as CurrentWorkEmpty).closedRemotely, isFalse);
    });

    test('a read landing after the Driver\'s own delivery is dropped', () async {
      await cubit.loadCurrentWork();
      repository.result = const Right<Failure, CurrentWork?>(null);
      repository.currentWorkGate = Completer<void>();

      // A background check is out when the Driver completes the delivery.
      final Future<void> check = cubit.refreshIfActive();
      await cubit.applyTransition(
        WorkTransition(
          orderId: sampleWork.orderId,
          status: WorkStatus.delivered,
          statusVersion: 9,
        ),
      );
      repository.currentWorkGate!.complete();
      await check;

      expect(cubit.state, const CurrentWorkEmpty());
    });

    test('a delivery the Driver completed is not a remote close', () async {
      await cubit.loadCurrentWork();

      await cubit.applyTransition(
        WorkTransition(
          orderId: sampleWork.orderId,
          status: WorkStatus.delivered,
          statusVersion: 7,
        ),
      );

      expect(cubit.state, const CurrentWorkEmpty());
    });
  });

  test('a load that must not keep stale content shows loading first', () async {
    repository.result = const Right<Failure, CurrentWork?>(null);
    await cubit.loadCurrentWork();
    repository.result = const Right<Failure, CurrentWork?>(sampleWork);

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<CurrentWorkState>[
        const CurrentWorkLoading(),
        const CurrentWorkLoaded(sampleWork),
      ]),
    );

    await cubit.loadCurrentWork(keepContent: false);
    await expectation;
  });

  test('a failure emits its message', () async {
    repository.result = const Left<Failure, CurrentWork?>(
      NetworkFailure(message: 'No internet'),
    );

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder(<CurrentWorkState>[
        const CurrentWorkLoading(),
        const CurrentWorkError('No internet'),
      ]),
    );

    await cubit.loadCurrentWork();
    await expectation;
  });

  test('reset drops the loaded order', () async {
    await cubit.loadCurrentWork();

    cubit.reset();

    expect(cubit.state, const CurrentWorkInitial());
  });

  group('applyTransition', () {
    test(
      'updates the loaded order to the confirmed status and version',
      () async {
        await cubit.loadCurrentWork();

        await cubit.applyTransition(pickedUpTransition);

        expect(
          cubit.state,
          CurrentWorkLoaded(sampleWork.withStatus(WorkStatus.pickedUp, 7)),
        );
      },
    );

    test('a delivered order leaves no active work', () async {
      await cubit.loadCurrentWork();

      await cubit.applyTransition(
        const WorkTransition(
          orderId: 100001,
          status: WorkStatus.delivered,
          statusVersion: 8,
        ),
      );

      expect(cubit.state, const CurrentWorkEmpty());
    });

    test('a transition for another order re-reads current work', () async {
      await cubit.loadCurrentWork();
      final int callsBefore = repository.currentWorkCalls;

      await cubit.applyTransition(
        const WorkTransition(
          orderId: 42,
          status: WorkStatus.pickedUp,
          statusVersion: 2,
        ),
      );

      expect(repository.currentWorkCalls, callsBefore + 1);
    });
  });
}
