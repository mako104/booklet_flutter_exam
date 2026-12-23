import 'package:booklet_exam/core/error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('wrong password maps to invalid credentials', () {
    expect(mapError(FirebaseAuthException(code: 'wrong-password')), 'err_invalid_credentials');
    expect(mapError(FirebaseAuthException(code: 'invalid-credential')), 'err_invalid_credentials');
  });

  test('email already in use', () {
    expect(mapError(FirebaseAuthException(code: 'email-already-in-use')), 'err_email_in_use');
  });

  test('network errors', () {
    expect(mapError(FirebaseAuthException(code: 'network-request-failed')), 'err_network');
    final dio = DioException(requestOptions: RequestOptions(path: '/'), type: DioExceptionType.connectionError);
    expect(mapError(dio), 'err_network');
  });

  test('timeouts and server errors from Dio', () {
    final t = DioException(requestOptions: RequestOptions(path: '/'), type: DioExceptionType.receiveTimeout);
    expect(mapError(t), 'err_timeout');
    final s = DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: RequestOptions(path: '/'), statusCode: 500),
    );
    expect(mapError(s), 'err_server');
  });

  test('unknown error', () => expect(mapError(StateError('x')), 'err_unknown'));
}
