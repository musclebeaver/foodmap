import 'package:client/core/network/dio_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NaverMapRepository {
  final Dio _dio;

  NaverMapRepository(this._dio);

  Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    try {
      final response = await _dio
          .get('/api/v1/map/search', queryParameters: {'query': query});
      final List items = response.data['items'] ?? [];
      return items.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  Future<void> registerToGroup(int groupId, Map<String, dynamic> place) async {
    await _dio.post('/groups/$groupId/restaurants', data: {
      'naverPlaceId':
          place['mapx'] + place['mapy'], // 네이버 API에서 제공하는 좌표 조합을 임시 ID로 사용
      'name':
          place['title'].replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''), // 태그 제거
      'address': place['address'],
      'roadAddress': place['roadAddress'],
      'latitude': double.parse(place['mapy']) /
          10000000.0, // 단순 변환 로직 (실제 KATECH 변환 필요 가능)
      'longitude': double.parse(place['mapx']) / 10000000.0,
    });
  }

  Future<List<Map<String, dynamic>>> getGroupRestaurants(int groupId) async {
    try {
      final response = await _dio.get('/groups/$groupId/restaurants');
      final List items = response.data ?? [];
      return items.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }
}

final naverMapRepositoryProvider = Provider<NaverMapRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return NaverMapRepository(dio);
});
