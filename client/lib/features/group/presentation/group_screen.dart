import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:client/features/group/data/group_repository.dart';
import 'package:client/features/group/domain/group_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GroupScreen extends ConsumerStatefulWidget {
  const GroupScreen({super.key});

  @override
  ConsumerState<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends ConsumerState<GroupScreen> {
  void _showCreateGroupDialog() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('새 그룹 만들기'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: '그룹 이름',
            hintText: '예: 학교 동기들, 잠실 맛집탐방',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('취소')),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                try {
                  await ref
                      .read(groupRepositoryProvider)
                      .createGroup(nameController.text);
                  if (mounted) {
                    Navigator.pop(context);
                    ref.invalidate(myGroupsProvider);
                  }
                } catch (e) {
                  _showSnackBar('그룹 생성 실패: $e');
                }
              }
            },
            child: const Text('생성'),
          ),
        ],
      ),
    );
  }

  void _showJoinGroupDialog() {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('초대 코드로 가입'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(
            labelText: '6자리 초대 코드',
            hintText: '예: ABC123',
          ),
          maxLength: 6,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('취소')),
          ElevatedButton(
            onPressed: () async {
              if (codeController.text.length == 6) {
                try {
                  await ref
                      .read(groupRepositoryProvider)
                      .joinGroup(codeController.text.toUpperCase());
                  if (mounted) {
                    Navigator.pop(context);
                    ref.invalidate(myGroupsProvider);
                    _showSnackBar('그룹에 성공적으로 가입되었습니다!');
                  }
                } catch (e) {
                  _showSnackBar('가입 실패: 초대 코드를 확인해주세요.');
                }
              }
            },
            child: const Text('가입'),
          ),
        ],
      ),
    );
  }

  void _showMemberManagement(GroupModel group) async {
    final members =
        await ref.read(groupRepositoryProvider).getGroupMembers(group.id!);
    final currentUser = ref.read(authProvider).valueOrNull;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final TextEditingController searchController =
              TextEditingController();
          List<Map<String, dynamic>> filteredMembers = List.from(members);

          void filterMembers(String query) {
            setModalState(() {
              filteredMembers = members.where((m) {
                final nickname = m['nickname'].toString().toLowerCase();
                final email = m['email'].toString().toLowerCase();
                return nickname.contains(query.toLowerCase()) ||
                    email.contains(query.toLowerCase());
              }).toList();
            });
          }

          return AlertDialog(
            titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            contentPadding: const EdgeInsets.fromLTRB(8, 20, 8, 0),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text('${group.name} 멤버 관리',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis),
                ),
                IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: '멤버 검색 (이름 또는 이메일)',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onChanged: filterMembers,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  Expanded(
                    child: filteredMembers.isEmpty
                        ? const Center(child: Text('검색 결과가 없습니다.'))
                        : ListView.builder(
                            itemCount: filteredMembers.length,
                            itemBuilder: (context, index) {
                              final member = filteredMembers[index];
                              final isLeader = member['role'] == 'LEADER';
                              final isMe =
                                  member['email'] == currentUser?.email;

                              return ListTile(
                                leading: const CircleAvatar(
                                    radius: 18,
                                    child: Icon(Icons.person, size: 20)),
                                title: Text(
                                    '${member['nickname']} ${isMe ? "(나)" : ""}',
                                    style: const TextStyle(fontSize: 14)),
                                subtitle: Text(isLeader ? "그룹장" : "멤버",
                                    style: const TextStyle(fontSize: 12)),
                                trailing: (!isLeader &&
                                        group.creatorNickname ==
                                            currentUser?.nickname)
                                    ? IconButton(
                                        icon: const Icon(Icons.settings,
                                            color: Colors.orange, size: 20),
                                        onPressed: () =>
                                            _showPermissionSettings(
                                                group.id!, member, () {
                                          Navigator.pop(context);
                                          _showMemberManagement(group);
                                        }),
                                      )
                                    : null,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showPermissionSettings(
      int groupId, Map<String, dynamic> member, VoidCallback onUpdate) {
    bool canReg = member['canRegisterRestaurant'] ?? false;
    bool canDel = member['canDeleteRestaurant'] ?? false;
    bool canRev = member['canWriteReview'] ?? true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('${member['nickname']} 권한 설정'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('맛집 등록'),
                value: canReg,
                onChanged: (val) => setDialogState(() => canReg = val),
              ),
              SwitchListTile(
                title: const Text('맛집 삭제'),
                value: canDel,
                onChanged: (val) => setDialogState(() => canDel = val),
              ),
              SwitchListTile(
                title: const Text('리뷰 작성'),
                value: canRev,
                onChanged: (val) => setDialogState(() => canRev = val),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('취소')),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(groupRepositoryProvider)
                    .updateMemberPermission(groupId, member['userId'], {
                  'canRegisterRestaurant': canReg,
                  'canDeleteRestaurant': canDel,
                  'canWriteReview': canRev,
                });
                if (mounted) {
                  Navigator.pop(context);
                  onUpdate();
                }
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  final TextEditingController _groupSearchController = TextEditingController();

  @override
  void dispose() {
    _groupSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(myGroupsProvider);
    final searchQuery = ref.watch(groupSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('그룹 관리', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _groupSearchController,
              decoration: InputDecoration(
                hintText: '그룹 이름으로 검색...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _groupSearchController.clear();
                          ref.read(groupSearchQueryProvider.notifier).state =
                              '';
                        },
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.all(12),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                fillColor: Colors.white,
                filled: true,
              ),
              onSubmitted: (value) {
                ref.read(groupSearchQueryProvider.notifier).state = value;
              },
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_add_outlined, color: Colors.orange),
            onPressed: _showJoinGroupDialog,
            tooltip: '초대 코드로 가입',
          ),
        ],
      ),
      body: groupsAsync.when(
        data: (allGroups) {
          // 검색어 상태(Provider)에 따른 필터링 적용
          final groups = allGroups.where((g) {
            return g.name.toLowerCase().contains(searchQuery.toLowerCase());
          }).toList();

          if (allGroups.isEmpty && searchQuery.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_add_outlined,
                      size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('참여 중인 그룹이 없습니다.',
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _showCreateGroupDialog,
                    child: const Text('첫 그룹 만들기'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(myGroupsProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final group = groups[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    title: Text(group.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('초대코드: ${group.inviteCode}',
                              style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12)),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.settings_outlined),
                    onTap: () => _showMemberManagement(group),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('오류 발생: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateGroupDialog,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
