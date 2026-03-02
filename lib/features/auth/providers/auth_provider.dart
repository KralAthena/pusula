import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/env/app_env.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import 'auth_state.dart';

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});

class AuthNotifier extends Notifier<AuthState> {
  late final Dio _dio;
  late final SecureStorageService _storage;

  @override
  AuthState build() {
    _dio = ref.watch(dioProvider);
    _storage = ref.watch(secureStorageProvider);
    return const AuthState();
  }

  Future<void> checkInitialState() async {
    final token = await _storage.getAccessToken();
    if (token != null) {
      state = const AuthState(isAuthenticated: true);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AuthState(isLoading: true);

    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final accessToken = response.data['accessToken'];
      final refreshToken = response.data['refreshToken'];
      final tenantId =
          response.data['tenantId'] as String? ??
          '00000000-0000-0000-0000-000000000000';
      final userId = response.data['userId'] as String? ?? email;

      await _storage.saveTokens(accessToken, refreshToken);
      await _storage.saveUserInfo(tenantId, userId);

      state = const AuthState(isAuthenticated: true, isLoading: false);
    } on DioException catch (e) {
      if (isDevEnv && email == 'admin@pusula.com') {
        await _storage.saveUserInfo(
          '00000000-0000-0000-0000-000000000000',
          email,
        );
        state = const AuthState(isAuthenticated: true, isLoading: false);
        return;
      }
      String errorMessage = "Giriş başarısız.";
      if (e.response != null && e.response?.statusCode == 401) {
        errorMessage = "E-posta veya şifre hatalı.";
      } else if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        errorMessage =
            "Sunucuya ulaşılamıyor. Go API çalışıyor mu? (backend/go-api → go run main.go)";
      }
      state = AuthState(
        isAuthenticated: false,
        isLoading: false,
        error: errorMessage,
      );
    } catch (e) {
      if (isDevEnv && email == 'admin@pusula.com') {
        await _storage.saveUserInfo(
          '00000000-0000-0000-0000-000000000000',
          email,
        );
        state = const AuthState(isAuthenticated: true, isLoading: false);
        return;
      }
      state = AuthState(
        isAuthenticated: false,
        isLoading: false,
        error: "Ağ hatası. Backend servisleri açık mı?",
      );
    }
  }

  Future<void> logout() async {
    await _storage.clearTokens();
    state = const AuthState(isAuthenticated: false);
  }
}
