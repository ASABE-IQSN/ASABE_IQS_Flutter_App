import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'config.dart';
import 'auth/token_store.dart';

import 'dart:developer';

final secureStorageProvider = Provider((ref) => const FlutterSecureStorage());

final tokenStoreProvider = Provider<TokenStore>((ref) {
  return TokenStore(ref.watch(secureStorageProvider));
});

/// Dio client for the Django REST API (JWT-authenticated)
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));

  final tokenStore = ref.read(tokenStoreProvider);

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        log('[REST] ${options.method} ${options.baseUrl}${options.path}');

        final token = await tokenStore.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        log('[REST] ${response.statusCode} ${response.requestOptions.uri}');
        handler.next(response);
      },
      onError: (DioException e, handler) async {
        // Auto-refresh on 401
        if (e.response?.statusCode == 401) {
          final refresh = await tokenStore.getRefreshToken();
          if (refresh != null) {
            try {
              final refreshDio = Dio(BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
              ));
              final res = await refreshDio.post('/auth/refresh/', data: {
                'refresh': refresh,
              });
              final newAccess = res.data['access'] as String;
              final newRefresh = (res.data['refresh'] as String?) ?? refresh;
              await tokenStore.setTokens(
                  access: newAccess, refresh: newRefresh);

              // Retry the original request
              final opts = e.requestOptions;
              opts.headers['Authorization'] = 'Bearer $newAccess';
              final retryRes = await dio.fetch(opts);
              return handler.resolve(retryRes);
            } catch (_) {
              await tokenStore.clear();
            }
          }
        }
        log('[REST] ERROR ${e.response?.statusCode} ${e.requestOptions.uri}');
        handler.next(e);
      },
    ),
  );

  return dio;
});

/// Dio client for the Flask Live/SSE API (no auth needed)
final liveDioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    baseUrl: AppConfig.liveApiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));
});
