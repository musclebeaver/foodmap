import 'package:client/features/auth/data/auth_repository.dart';
import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {
    return;
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final token =
          await ref.read(authRepositoryProvider).login(email, password);
      await ref.read(authProvider.notifier).login(token);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow; // Screen의 try-catch에서 잡을 수 있도록 던짐
    }
  }
}

final loginControllerProvider =
    AsyncNotifierProvider.autoDispose<LoginController, void>(() {
  return LoginController();
});
