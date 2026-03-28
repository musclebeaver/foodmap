import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('마이페이지', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 프로필 섹션
            _buildProfileSection(user),
            const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

            // 맛집 활동 섹션
            _buildMenuSection(
              title: '맛집 활동',
              items: [
                _MenuItem(Icons.restaurant, '나의 맛집 관리',
                    subtitle: '내가 등록한 맛집들을 관리해요', onTap: () {}),
                _MenuItem(Icons.rate_review_outlined, '리뷰 관리', onTap: () {}),
                _MenuItem(Icons.favorite_border, '저장한 맛집',
                    subtitle: '가보고 싶은 맛집 리스트', onTap: () {}),
              ],
            ),
            const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

            // 그룹 및 친구 섹션
            _buildMenuSection(
              title: '그룹 & 인맥',
              items: [
                _MenuItem(Icons.groups_outlined, '참여 중인 그룹', onTap: () {}),
                _MenuItem(Icons.person_add_alt_1_outlined, '친구 초대하기',
                    onTap: () {}),
              ],
            ),
            const Divider(thickness: 8, color: Color(0xFFF5F5F5)),

            // 서비스 설정 섹션
            _buildMenuSection(
              title: '서비스 설정',
              items: [
                _MenuItem(Icons.workspace_premium_outlined, '프리미엄 멤버십',
                    subtitle: user?.isPremium == true
                        ? '이미 구독 중입니다'
                        : '맛집 등록 무제한 & 광고 제거',
                    color: Colors.orange,
                    onTap: () {}),
                _MenuItem(Icons.notifications_none, '알림 설정', onTap: () {}),
                _MenuItem(Icons.help_outline, '고객센터', onTap: () {}),
                _MenuItem(Icons.info_outline, '공지사항', onTap: () {}),
                _MenuItem(Icons.logout, '로그아웃', color: Colors.red,
                    onTap: () async {
                  await ref.read(authProvider.notifier).logout();
                }),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(dynamic user) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.grey[200],
            backgroundImage: user?.profileImage != null
                ? NetworkImage(user!.profileImage!)
                : null,
            child: user?.profileImage == null
                ? const Icon(Icons.person, size: 40, color: Colors.grey)
                : null,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user?.nickname ?? '로그인이 필요합니다',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    if (user?.isPremium == true)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('PREMIUM',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? '',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(
      {required String title, required List<_MenuItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
        ),
        ...items.map((item) => _buildListTile(item)),
      ],
    );
  }

  Widget _buildListTile(_MenuItem item) {
    return ListTile(
      leading: Icon(item.icon, color: item.color ?? Colors.black87),
      title: Text(item.title,
          style: TextStyle(color: item.color, fontWeight: FontWeight.w500)),
      subtitle: item.subtitle != null
          ? Text(item.subtitle!, style: const TextStyle(fontSize: 12))
          : null,
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: item.onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? color;

  _MenuItem(this.icon, this.title,
      {this.subtitle, required this.onTap, this.color});
}
