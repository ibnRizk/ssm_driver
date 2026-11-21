import 'package:equatable/equatable.dart';

import '../../domain/entities/current_work.dart';

sealed class CurrentWorkState extends Equatable {
  const CurrentWorkState();

  @override
  List<Object?> get props => [];
}

class CurrentWorkInitial extends CurrentWorkState {
  const CurrentWorkInitial();
}

class CurrentWorkLoading extends CurrentWorkState {
  const CurrentWorkLoading();
}

class CurrentWorkLoaded extends CurrentWorkState {
  final CurrentWork work;

  const CurrentWorkLoaded(this.work);

  @override
  List<Object?> get props => [work];
}

/// The Driver has no accepted active order.
///
/// [closedOrderId] is set when a refresh found the order on screen gone —
/// not delivered by this Driver, but cancelled or closed server-side (e.g.
/// an admin closing an overdue trip, audit 2026-11 §3.7).
class CurrentWorkEmpty extends CurrentWorkState {
  final int? closedOrderId;

  const CurrentWorkEmpty({this.closedOrderId});

  bool get closedRemotely => closedOrderId != null;

  @override
  List<Object?> get props => [closedOrderId];
}

class CurrentWorkError extends CurrentWorkState {
  final String message;

  const CurrentWorkError(this.message);

  @override
  List<Object?> get props => [message];
}
