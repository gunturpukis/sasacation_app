import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:sasacation/core/env_config.dart';
import 'package:sasacation/core/session_store.dart';

class ApiClient {
  ApiClient._();

  /// Callback global saat server membalas 401 (sesi kedaluwarsa/dicabut).
  /// Dipasang dari lapisan app (lihat `main.dart`) untuk logout + redirect.
  static void Function()? onUnauthorized;

  static String get baseUrl => EnvConfig.baseUrl;

  static final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {
              'Content-Type': 'application/json',
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              // Attach JWT token ke setiap request (dari secure storage).
              final token = await SessionStore.getToken();
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
              return handler.next(options);
            },
            onError: (DioException e, handler) async {
              // 401 = token tidak valid/kedaluwarsa. Bersihkan sesi terpusat
              // lalu beri tahu lapisan UI agar redirect ke login.
              if (e.response?.statusCode == 401) {
                await SessionStore.clear();
                onUnauthorized?.call();
              }
              if (kDebugMode) {
                debugPrint(
                  'Dio Error ${e.response?.statusCode} ${e.requestOptions.method} '
                  '${e.requestOptions.path}: ${e.message}',
                );
              }
              return handler.next(e);
            },
          ),
        );

  static Dio get instance => _dio;

  // Helper methods
  static Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  static Future<Response> post(
    String path, {
    dynamic data,
    Duration? timeout,
  }) => _dio.post(
    path,
    data: data,
    // Override timeout per-request. Dipakai untuk endpoint AI yang jalan
    // di atas Ollama lokal (bisa 30-90+ detik), jauh lebih lambat dari
    // endpoint biasa (auth, hotels, dst) yang tetap pakai timeout default.
    options: timeout != null
        ? Options(sendTimeout: timeout, receiveTimeout: timeout)
        : null,
  );

  static Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  static Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);

  static Future<Response> delete(String path) => _dio.delete(path);
}
