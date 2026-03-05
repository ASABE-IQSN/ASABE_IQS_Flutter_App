import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dio_provider.dart';

class AuthState {
  const AuthState({this.user, this.isLoading = false, this.error});

  final Map<String, dynamic>? user;
  final bool isLoading;
  final String? error;

  bool get isLoggedIn => user != null;
  String get displayName => user?['username'] ?? '';
  String get email => user?['email'] ?? '';
  List get teams => (user?['teams'] as List?) ?? [];
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._dio, this._tokenStore) : super(const AuthState()) {
    _tryLoadUser();
  }

  final Dio _dio;
  final dynamic _tokenStore;

  Future<void> _tryLoadUser() async {
    final token = await _tokenStore.getAccessToken();
    if (token == null) return;
    try {
      final res = await _dio.get('/auth/me/');
      state = AuthState(user: res.data as Map<String, dynamic>);
    } catch (_) {
      // Token expired or invalid – stay logged out
    }
  }

  Future<void> login(String username, String password) async {
    state = const AuthState(isLoading: true);
    try {
      final res = await _dio.post('/auth/login/', data: {
        'username': username,
        'password': password,
      });
      await _tokenStore.setTokens(
        access: res.data['access'] as String,
        refresh: res.data['refresh'] as String,
      );
      final me = await _dio.get('/auth/me/');
      state = AuthState(user: me.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final msg = e.response?.data?['detail']?.toString() ?? 'Login failed';
      state = AuthState(error: msg);
    }
  }

  Future<void> logout() async {
    await _tokenStore.clear();
    state = const AuthState();
  }

  Future<String?> register(String username, String email, String password) async {
    try {
      await _dio.post('/auth/register/', data: {
        'username': username,
        'email': email,
        'password': password,
      });
      return null; // success
    } on DioException catch (e) {
      return e.response?.data?['detail']?.toString() ?? 'Registration failed';
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(dioProvider),
    ref.watch(tokenStoreProvider),
  );
});
