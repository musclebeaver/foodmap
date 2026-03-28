import 'package:client/features/home/domain/ad_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/core/network/dio_provider.dart';

class AdRepository {
  final Dio _dio;

  AdRepository(this._dio);

  Future<List<AdModel>> getAds() async {
    try {
      final response = await _dio.get('/api/v1/ads');
      return (response.data as List)
          .map((json) => AdModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
}

final adRepositoryProvider = Provider<AdRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdRepository(dio);
});

final activeAdsProvider = FutureProvider<List<AdModel>>((ref) {
  return ref.watch(adRepositoryProvider).getAds();
});
