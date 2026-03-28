class UserModel {
  final int userId;
  final String email;
  final String nickname;
  final String? profileImage;
  final String role; // USER, PREMIUM, ADMIN

  UserModel({
    required this.userId,
    required this.email,
    required this.nickname,
    this.profileImage,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: (json['userId'] as num?)?.toInt() ?? 0, // null 방어 및 타입 변환 안전성 확보
      email: json['email'] as String? ?? '',
      nickname: json['nickname'] as String? ?? 'User',
      profileImage: json['profileImage'] as String?,
      role: json['role'] as String? ?? 'USER',
    );
  }

  // 권한 체크 헬퍼 메소드
  bool get isPremium => role == 'PREMIUM' || role == 'ADMIN';
  bool get isAdmin => role == 'ADMIN';
}
