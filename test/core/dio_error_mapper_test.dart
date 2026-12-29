import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_driver/core/api/dio_error_mapper.dart';
import 'package:ssm_driver/core/error/api_error_codes.dart';
import 'package:ssm_driver/core/error/exceptions.dart';
import 'package:ssm_driver/core/error/failures.dart';

import '../helpers/key_localizations.dart';

/// A server answer of [status] with [data], as Dio reports it.
DioException _answer(int status, dynamic data) {
  final RequestOptions options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: data,
    ),
  );
}

void main() {
  useKeyLocalizations();

  group('the network boundary keeps the server\'s status and code', () {
    test('422 order-transition-invalid survives into the failure', () {
      final AppException e = mapDioError(
        _answer(422, <String, dynamic>{
          'errors': <dynamic>[
            <String, dynamic>{
              'code': 'order-transition-invalid',
              'message': 'Order is no longer available.',
            },
          ],
        }),
      );

      expect(e, isA<ServerException>());
      final Failure f = e.toFailure();
      expect(f, isA<ServerFailure>());
      expect(f.statusCode, 422);
      expect(f.code, ApiErrorCode.orderTransitionInvalid);
      expect(f.message, 'Order is no longer available.');
    });

    test('422 otp-incorrect survives into the failure', () {
      final Failure f = mapDioError(
        _answer(422, <String, dynamic>{
          'errors': <dynamic>[
            <String, dynamic>{'code': 'otp-incorrect', 'message': 'Wrong code'},
          ],
        }),
      ).toFailure();

      expect(f.statusCode, 422);
      expect(f.code, ApiErrorCode.otpIncorrect);
    });

    test('a 422 validation body without errors keeps status, no code', () {
      final Failure f = mapDioError(
        _answer(422, <String, dynamic>{'message': 'The otp is invalid.'}),
      ).toFailure();

      expect(f.statusCode, 422);
      expect(f.code, isNull);
    });

    test('a top-level code is read when there is no errors list', () {
      final Failure f = mapDioError(
        _answer(409, <String, dynamic>{
          'code': 'assignment-conflict',
          'message': 'Conflict',
        }),
      ).toFailure();

      expect(f.statusCode, 409);
      expect(f.code, 'assignment-conflict');
      expect(f.message, 'Conflict');
    });

    test('an HTML error page keeps the status without crashing', () {
      final Failure f = mapDioError(
        _answer(500, '<html>Server Error</html>'),
      ).toFailure();

      expect(f.statusCode, 500);
      expect(f.code, isNull);
    });
  });

  test('401 is an unauthorized failure (ends the session)', () {
    final AppException e = mapDioError(
      _answer(401, <String, dynamic>{'message': 'Unauthenticated.'}),
    );

    expect(e, isA<UnauthorizedException>());
    expect(e.message, 'Unauthenticated.');
  });

  test('a timeout is a network failure: the outcome is unknown', () {
    final AppException e = mapDioError(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.receiveTimeout,
      ),
    );

    expect(e.toFailure(), isA<NetworkFailure>());
  });

  test('an error body received as bytes keeps its message', () {
    final AppException e = mapDioError(
      _answer(404, utf8.encode('{"message": "Not found."}')),
    );

    expect(e.message, 'Not found.');
  });

  test('a non-JSON error body received as bytes falls back', () {
    final AppException e = mapDioError(_answer(502, utf8.encode('<html>')));

    expect(e.message, 'something_went_wrong');
  });
}
