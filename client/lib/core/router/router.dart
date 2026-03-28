import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:client/features/auth/presentation/login_screen.dart';
import 'package:client/features/auth/presentation/register_screen.dart';
import 'package:client/features/main/presentation/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // 1. 로딩 중이거나 에러 상태일 때는 리다이렉트 판단을 유보합니다.
      if (authState.isLoading || authState.hasError) return null;

      final user = authState.valueOrNull;
      final isLoggedIn = user != null;
      final isLoggingIn = state.matchedLocation == '/login';
      final isRegistering = state.matchedLocation == '/register';

      // 2. 비로그인 상태일 때
      if (!isLoggedIn) {
        if (isLoggingIn ||
            isRegistering ||
            state.matchedLocation == '/oauth2/redirect') {
          return null;
        }
        return '/login';
      }

      // 3. 로그인 상태일 때 (로그인/회원가입 페이지 접근 차단)
      if (isLoggedIn && (isLoggingIn || isRegistering)) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/oauth2/redirect',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];
          if (token != null) {
            Future(() async {
              await ref.read(authProvider.notifier).login(token);
            });
          }
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        },
      ),
    ],
  );
});
