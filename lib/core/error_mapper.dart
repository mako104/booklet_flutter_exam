import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Централизованная обработка ошибок: любое исключение -> ключ локализации.
/// UI показывает `context.tr(key)`, поэтому тексты ошибок переводятся на 3 языка.
String mapError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'err_invalid_credentials';
      case 'email-already-in-use':
        return 'err_email_in_use';
      case 'weak-password':
        return 'err_weak_password';
      case 'network-request-failed':
        return 'err_network';
      case 'too-many-requests':
        return 'err_too_many';
      case 'user-disabled':
        return 'err_user_disabled';
      case 'requires-recent-login':
        return 'err_relogin';
      default:
        return 'err_auth';
    }
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'unavailable':
      case 'network-request-failed':
        return 'err_network';
      case 'permission-denied':
        return 'err_permission';
      default:
        return 'err_firebase';
    }
  }
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'err_timeout';
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode ?? 0;
        return code == 429 ? 'err_too_many' : 'err_server';
      default:
        return 'err_network';
    }
  }
  if (error is SocketException) return 'err_network';
  return 'err_unknown';
}
