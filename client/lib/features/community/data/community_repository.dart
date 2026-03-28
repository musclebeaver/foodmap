import 'package:client/core/network/dio_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommunityRestaurantModel {
  final int id;
  final String name;
  final String address;
  final String? imageUrl;
  final String category;
  final String creatorNickname;
  final String createdAt;

  CommunityRestaurantModel({
    required this.id,
    required this.name,
    required this.address,
    this.imageUrl,
    required this.category,
    required this.creatorNickname,
    required this.createdAt,
  });

  factory CommunityRestaurantModel.fromJson(Map<String, dynamic> json) {
    return CommunityRestaurantModel(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String? ?? '기타',
      creatorNickname: json['creatorNickname'] as String? ?? '익명',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}

class CommunityRepository {
  final Dio _dio;

  CommunityRepository(this._dio);

  Future<List<CommunityRestaurantModel>> getRestaurants(String category) async {
    try {
      final response = await _dio.get('/community/restaurants',
          queryParameters: {'category': category});
      return (response.data as List)
          .map((json) => CommunityRestaurantModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> createRestaurant({
    required String name,
    required String address,
    required String category,
  }) async {
    await _dio.post('/community/restaurants', data: {
      'name': name,
      'address': address,
      'category': category,
    });
  }
}

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(ref.watch(dioProvider));
});

// 현재 선택된 카테고리 상태 관리 (기본값: '전체')
final selectedCategoryProvider = StateProvider<String>((ref) => '전체');

final communityRestaurantsProvider =
    FutureProvider<List<CommunityRestaurantModel>>((ref) {
  final category = ref.watch(selectedCategoryProvider);
  return ref.watch(communityRepositoryProvider).getRestaurants(category);
});
