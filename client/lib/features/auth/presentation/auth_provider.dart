import 'package:client/features/auth/data/auth_repository.dart';
import 'package:client/features/auth/domain/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/network/token_repository.dart';

class AuthNotifier extends AutoDisposeAsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    // 토큰 변화를 감시하여 자동으로 유저 정보 로드
    final token = await ref.watch(tokenRepositoryProvider.future);
    if (token == null) return null;

    try {
      return await ref.read(authRepositoryProvider).getMe();
    } catch (e) {
      return null;
    }
  }

  Future<void> login(String token) async {
    // 1. 토큰 저장 (tokenRepositoryProvider가 watch하고 있으므로 build가 다시 호출됨)
    await ref.read(tokenRepositoryProvider.notifier).saveToken(token);

    // 2. build가 완료될 때까지 기다림
    await future;
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {}
    await ref.read(tokenRepositoryProvider.notifier).deleteToken();
    // 토큰 삭제 후 state가 null이 될 때까지 기다림
    ref.invalidateSelf();
  }
}

final authProvider =
    AsyncNotifierProvider.autoDispose<AuthNotifier, UserModel?>(() {
  return AuthNotifier();
});
