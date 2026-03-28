import 'package:dio/dio.dart';
import 'package:client/core/network/token_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      // 웹 환경은 localhost, 안드로이드 에뮬레이터는 10.0.2.2 사용
      baseUrl: kIsWeb
          ? 'http://localhost:8080/api/v1'
          : 'http://10.0.2.2:8080/api/v1',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 토큰 저장소에서 최신 토큰을 가져와 헤더에 추가
        final token = await ref.read(tokenRepositoryProvider.future);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (e, handler) {
        // 401 에러 발생 시 로그아웃 처리 등을 할 수 있음
        return handler.next(e);
      },
    ),
  );

  return dio;
});
