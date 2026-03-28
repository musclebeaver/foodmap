import 'package:client/features/auth/data/auth_repository.dart';
import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_naver_login/flutter_naver_login.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

class SocialLoginController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {
    return;
  }

  Future<void> loginWithKakao() async {
    state = const AsyncValue.loading();
    try {
      bool isInstalled = await isKakaoTalkInstalled();
      OAuthToken oauthToken = isInstalled
          ? await UserApi.instance.loginWithKakaoTalk()
          : await UserApi.instance.loginWithKakaoAccount();

      final user = await UserApi.instance.me();

      final token = await ref.read(authRepositoryProvider).socialLogin(
            email: user.kakaoAccount?.email ?? '',
            nickname: user.kakaoAccount?.profile?.nickname ?? 'Kakao User',
            profileImage: user.kakaoAccount?.profile?.profileImageUrl,
            provider: 'KAKAO',
            providerId: user.id.toString(),
          );

      await ref.read(authProvider.notifier).login(token);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      debugPrint('Kakao Login Error: $e');
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> loginWithNaver() async {
    state = const AsyncValue.loading();
    try {
      final res = await FlutterNaverLogin.logIn();

      if (res.status.name == 'loggedIn') {
        final account = res.account;
        if (account == null) throw Exception('Naver account data is missing');

        final token = await ref.read(authRepositoryProvider).socialLogin(
              email: account.email ?? '',
              nickname: account.nickname ?? 'Naver User',
              profileImage: account.profileImage,
              provider: 'NAVER',
              providerId: account.id ?? '',
            );

        await ref.read(authProvider.notifier).login(token);
        state = const AsyncValue.data(null);
      } else {
        throw Exception('Naver login failed: ${res.status}');
      }
    } catch (e, stack) {
      debugPrint('Naver Login Error: $e');
      state = AsyncValue.error(e, stack);
    }
  }
}

final socialLoginControllerProvider =
    AsyncNotifierProvider.autoDispose<SocialLoginController, void>(() {
  return SocialLoginController();
});
