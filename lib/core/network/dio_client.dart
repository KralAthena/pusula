import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/secure_storage_service.dart';
import 'app_host.dart';

/// Set from app so token refresh can trigger logout without circular dependency.
void Function()? _tokenRefreshLogoutCallback;

void setTokenRefreshLogoutCallback(void Function() callback) {
  _tokenRefreshLogoutCallback = callback;
}

final dioProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final baseUrl = apiBaseUrl;

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  Future<String?> _refreshTokens() async {
    final refreshToken = await secureStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
      options: Options(extra: {'skipAuth': true}, headers: <String, dynamic>{}),
    );
    final access = response.data?['accessToken'] as String?;
    final refresh = response.data?['refreshToken'] as String?;
    if (access != null) {
      await secureStorage.saveTokens(access, refresh ?? refreshToken);
      return access;
    }
    return null;
  }

  void _logout() {
    _tokenRefreshLogoutCallback?.call();
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.extra['skipAuth'] == true) {
          return handler.next(options);
        }
        final token = await secureStorage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        final requestOptions = e.requestOptions;
        if (requestOptions.extra['skipAuth'] == true ||
            requestOptions.path.contains('auth/refresh')) {
          _logout();
          return handler.next(e);
        }
        if (e.response?.statusCode != 401) {
          return handler.next(e);
        }

        final inFlight = _refreshCompleter;
        if (inFlight != null) {
          await inFlight.future;
          final newToken = await secureStorage.getAccessToken();
          if (newToken != null) {
            requestOptions.headers['Authorization'] = 'Bearer $newToken';
            try {
              final response = await dio.fetch(requestOptions);
              return handler.resolve(response);
            } catch (err) {
              return handler.next(err is DioException ? err : e);
            }
          }
          return handler.next(e);
        }

        final completer = Completer<void>();
        _refreshCompleter = completer;
        try {
          final newAccess = await _refreshTokens();
          completer.complete();
          _refreshCompleter = null;
          if (newAccess != null) {
            requestOptions.headers['Authorization'] = 'Bearer $newAccess';
            try {
              final response = await dio.fetch(requestOptions);
              return handler.resolve(response);
            } catch (err) {
              return handler.next(err is DioException ? err : e);
            }
          }
          _logout();
          return handler.next(e);
        } catch (err) {
          completer.completeError(err);
          _refreshCompleter = null;
          _logout();
          return handler.next(e);
        }
      },
    ),
  );

  return dio;
});

Completer<void>? _refreshCompleter;
