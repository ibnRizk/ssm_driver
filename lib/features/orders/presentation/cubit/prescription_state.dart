import 'dart:typed_data';

import 'package:equatable/equatable.dart';

sealed class PrescriptionState extends Equatable {
  const PrescriptionState();

  @override
  List<Object?> get props => [];
}

class PrescriptionLoading extends PrescriptionState {
  const PrescriptionLoading();
}

class PrescriptionLoaded extends PrescriptionState {
  final Uint8List image;

  const PrescriptionLoaded(this.image);

  @override
  List<Object?> get props => [image];
}

class PrescriptionFailed extends PrescriptionState {
  final String message;

  const PrescriptionFailed(this.message);

  @override
  List<Object?> get props => [message];
}
