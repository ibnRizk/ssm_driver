import 'dart:convert';

import 'package:dio/dio.dart';

import '../base_classes/api_error.dart';
import '../error/exceptions.dart';
import '../utils/values/strings.dart';
import 'status_code.dart';

/// Maps a failed Dio request to the app's typed exception, keeping the HTTP
/// status and the backend's machine error code on [ServerException] so the
/// layers above can react to them (e.g. `422 order-transition-invalid`).
///
/// A pure function — no client, storage or globals — so the network
/// boundary's error contract is unit-testable on its own.
AppException mapDioError(DioException error) {
  final int? status = error.response?.statusCode;
  final dynamic data = _decoded(error.response?.data);

  // 403 is not an auth failure in this API — it carries validation errors
  // (register/login) and the approval gate, so it must not end the session.
  if (status == StatusCode.unauthorized) {
    return UnauthorizedException(message: _messageOf(data));
  }

  final String? code = _codeOf(data);

  if (status == StatusCode.unProcessableContent &&
      data is Map<String, dynamic> &&
      data['errors'] == null) {
    return ServerException(
      message: APIError.fromJson(data).getFirstError(),
      statusCode: status,
      code: code,
    );
  }

  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => InternetConnectionException(
      message: Strings.noInternetConnection,
    ),
    DioExceptionType.cancel => ServerException(
      message: Strings.requestCancelled,
    ),
    _ => ServerException(
      message: _messageOf(data),
      statusCode: status,
      code: code,
    ),
  };
}

/// A request for bytes gets its error body as bytes too; read the JSON
/// envelope back out. `null` when it isn't JSON.
dynamic _decoded(dynamic data) {
  if (data is! List<int>) return data;
  try {
    return jsonDecode(utf8.decode(data));
  } on FormatException {
    return null;
  }
}

/// The machine code of the first error (`errors[0].code`), or a top-level
/// `code`; `null` when the body carries neither.
String? _codeOf(dynamic data) {
  if (data is! Map) return null;
  final dynamic errors = data['errors'];
  if (errors is List && errors.isNotEmpty) {
    final dynamic first = errors.first;
    final dynamic code = first is Map ? first['code'] : null;
    if (code is String) return code;
  }
  final dynamic code = data['code'];
  return code is String ? code : null;
}

/// Indexing `data['message']` directly throws whenever the server answers
/// with an HTML error page or a bare string, masking the real failure.
///
/// Backend envelope: `{"errors": [{"code": "...", "message": "..."}]}`.
String _messageOf(dynamic data) {
  if (data is Map) {
    final dynamic errors = data['errors'];
    if (errors is List && errors.isNotEmpty) {
      final dynamic first = errors.first;
      if (first is Map && first['message'] != null) {
        return first['message'].toString();
      }
      // The approval gate answers with a code only, no message.
      if (first is Map && first['code'] == 'driver-not-approved') {
        return Strings.errorDriverNotApproved;
      }
      return Strings.somethingWentWrong;
    }
    if (data['message'] != null) return data['message'].toString();
  }
  if (data == null) return Strings.somethingWentWrong;
  return data.toString();
}
