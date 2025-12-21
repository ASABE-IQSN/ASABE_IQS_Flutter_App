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

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final fullUrl =
            '${options.baseUrl}${options.path}';

        log('➡️ REQUEST');
        log('URL: ${options.method} $fullUrl');
        log('Headers: ${options.headers}');
        if (options.data != null) {
          log('Body: ${options.data}');
        }

        final token = await ref.read(tokenStoreProvider).getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        handler.next(options);
      },
      onResponse: (response, handler) {
        log('✅ RESPONSE');
        log('URL: ${response.requestOptions.uri}');
        log('Status: ${response.statusCode}');
        log('Data: ${response.data}');
        handler.next(response);
      },
      onError: (DioException e, handler) {
        log('❌ ERROR');
        log('URL: ${e.requestOptions.uri}');
        log('Status: ${e.response?.statusCode}');
        log('Data: ${e.response?.data}');
        log('Message: ${e.message}');
        handler.next(e);
      },
    ),
  );

  return dio;
});