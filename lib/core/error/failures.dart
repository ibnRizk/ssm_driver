import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  abstract final String? message;

  const Failure();

  @override
  List<Object?> get props => [message];
}

/// [statusCode] and [code] are the HTTP status and the backend's machine
/// error code (`{"errors": [{"code": "otp-incorrect", …}]}`) when the server
/// answered; both are `null` for failures raised on the device.
class ServerFailure extends Failure {
  @override
  final String? message;
  final int? statusCode;
  final String? code;

  const ServerFailure({this.message, this.statusCode, this.code});

  @override
  List<Object?> get props => [message, statusCode, code];
}

extension FailureCode on Failure {
  /// The backend's error code, when the server sent one.
  String? get code => switch (this) {
    final ServerFailure f => f.code,
    _ => null,
  };

  int? get statusCode => switch (this) {
    final ServerFailure f => f.statusCode,
    _ => null,
  };
}

class UnauthorizedFailure extends Failure {
  @override
  final String? message;

  const UnauthorizedFailure({this.message});
}

class CacheFailure extends Failure {
  @override
  final String? message;

  const CacheFailure({this.message});
}

class NetworkFailure extends Failure {
  @override
  final String? message;

  const NetworkFailure({this.message});
}

class FetchDataFailure extends Failure {
  @override
  final String? message;

  const FetchDataFailure({this.message});
}
