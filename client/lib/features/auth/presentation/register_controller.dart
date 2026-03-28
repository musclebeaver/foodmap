import 'package:client/features/auth/data/auth_repository.dart';
import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:client/features/auth/presentation/register_form_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegisterController extends AutoDisposeNotifier<RegisterFormState> {
  @override
  RegisterFormState build() {
    return const RegisterFormState();
  }

  void onEmailChanged(String value) => state = state.copyWith(email: value);
  void onPasswordChanged(String value) =>
      state = state.copyWith(password: value);
  void onConfirmPasswordChanged(String value) =>
      state = state.copyWith(confirmPassword: value); // 비밀번호 확인 필드 추가
  void onNicknameChanged(String value) =>
      state = state.copyWith(nickname: value);

  Future<void> submit() async {
    if (state.password != state.confirmPassword) {
      state = state.copyWith(errorMessage: "비밀번호가 일치하지 않습니다.");
      return;
    }

    if (state.password.length < 4) {
      state = state.copyWith(errorMessage: "비밀번호는 4자 이상이어야 합니다.");
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      // 중복 체크
      final isEmailDuplicate = await ref
          .read(authRepositoryProvider)
          .checkEmailDuplicate(state.email);

      if (isEmailDuplicate) {
        state =
            state.copyWith(isLoading: false, errorMessage: "이미 사용 중인 이메일입니다.");
        return;
      }

      final token = await ref.read(authRepositoryProvider).register(
            email: state.email,
            password: state.password,
            nickname: state.nickname,
            profileImage: state.profileImage,
            provider: state.provider,
            providerId: state.providerId,
          );
      await ref.read(authProvider.notifier).login(token);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: "회원가입에 실패했습니다.");
    }
  }
}

final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, RegisterFormState>(() {
  return RegisterController();
});
