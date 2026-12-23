import 'package:dio/dio.dart';

/// Настроенный Dio: таймауты и User-Agent (Open Library просит идентифицировать приложение).
Dio createDio() => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
          'User-Agent': 'Booklet/1.0 (student project; Flutter)',
        },
      ),
    );
