class RegisterFormState {
  final String email;
  final String password;
  final String confirmPassword;
  final String nickname;
  final String? profileImage;
  final String provider;
  final String? providerId;
  final bool isLoading;
  final String? errorMessage;

  const RegisterFormState({
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.nickname = '',
    this.profileImage,
    this.provider = 'LOCAL',
    this.providerId,
    this.isLoading = false,
    this.errorMessage,
  });

  RegisterFormState copyWith({
    String? email,
    String? password,
    String? confirmPassword,
    String? nickname,
    String? profileImage,
    String? provider,
    String? providerId,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RegisterFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      nickname: nickname ?? this.nickname,
      profileImage: profileImage ?? this.profileImage,
      provider: provider ?? this.provider,
      providerId: providerId ?? this.providerId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
