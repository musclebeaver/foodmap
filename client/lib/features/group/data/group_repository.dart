import 'package:client/features/group/domain/group_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/network/dio_provider.dart';

class GroupRepository {
  final Dio _dio;

  GroupRepository(this._dio);

  Future<List<GroupModel>> getMyGroups() async {
    try {
      debugPrint('GroupRepository: Fetching my groups...');
      final response = await _dio.get('/groups');
      return (response.data as List)
          .map((json) => GroupModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('GroupRepository: Fetch Groups Error - $e');
      return [];
    }
  }

  Future<GroupModel> createGroup(String name) async {
    try {
      debugPrint('GroupRepository: Creating group with name: $name');
      final response = await _dio.post('/groups', data: {'name': name});
      return GroupModel.fromJson(response.data);
    } catch (e) {
      debugPrint('GroupRepository: Create Group Error - $e');
      rethrow;
    }
  }

  Future<GroupModel> joinGroup(String inviteCode) async {
    try {
      debugPrint('GroupRepository: Joining group with code: $inviteCode');
      final response =
          await _dio.post('/groups/join', data: {'inviteCode': inviteCode});
      return GroupModel.fromJson(response.data);
    } catch (e) {
      debugPrint('GroupRepository: Join Group Error - $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getGroupMembers(int groupId) async {
    try {
      final response = await _dio.get('/groups/$groupId/members');
      return (response.data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateMemberPermission(
      int groupId, int userId, Map<String, bool> permissions) async {
    await _dio.patch('/groups/$groupId/members/$userId/permissions',
        data: permissions);
  }
}

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return GroupRepository(dio);
});

// 검색어 상태 관리
final groupSearchQueryProvider = StateProvider<String>((ref) => '');

final myGroupsProvider = FutureProvider<List<GroupModel>>((ref) {
  final query = ref.watch(groupSearchQueryProvider);
  // 검색어가 있을 때만 서버에 쿼리 전달 (백엔드 api 확장 고려)
  return ref.watch(groupRepositoryProvider).getMyGroups();
});
