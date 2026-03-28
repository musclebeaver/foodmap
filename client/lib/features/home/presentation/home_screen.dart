import 'package:client/core/exceptions/data_exception.dart';
import 'package:client/core/widgets/error_view.dart';
import 'package:client/features/home/data/ad_repository.dart';
import 'package:client/core/widgets/banner_ad_widget.dart';
import 'package:client/features/home/domain/ad_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adsAsync = ref.watch(activeAdsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gourmet Map',
            style:
                TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
        centerTitle: true,
      ),
      body: adsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) {
          final message = err is DioException
              ? DataException.fromDioError(err).message
              : '오류가 발생했습니다.';
          return ErrorView(
            message: message,
            onRetry: () => ref.refresh(activeAdsProvider),
          );
        },
        data: (ads) {
          final banners = ads.where((ad) => ad.adType == 'BANNER').toList();
          final events = ads.where((ad) => ad.adType == 'EVENT').toList();
          final magazines = ads.where((ad) => ad.adType == 'MAGAZINE').toList();

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Google AdMob 배너 광고
                const BannerAdWidget(),

                // 앱 내부 홍보 배너
                if (banners.isNotEmpty)
                  _buildBanner(banners.first)
                else
                  _buildDefaultBanner(),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('진행 중인 이벤트',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),

                // 이벤트 리스트
                SizedBox(
                  height: 140,
                  child: events.isEmpty
                      ? ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.all(16),
                          children: [
                            _buildEventCard('이벤트가\n없습니다.', Colors.grey),
                          ],
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.all(16),
                          itemCount: events.length,
                          itemBuilder: (context, index) {
                            final colors = [
                              Colors.blueAccent,
                              Colors.greenAccent,
                              Colors.purpleAccent
                            ];
                            return _buildEventCard(events[index].title,
                                colors[index % colors.length]);
                          },
                        ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('추천 맛집 매거진',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),

                // 추천 콘텐츠
                magazines.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('등록된 매거진이 없습니다.'),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: magazines.length,
                        itemBuilder: (context, index) {
                          final ad = magazines[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                    image: ad.imageUrl.isNotEmpty
                                        ? DecorationImage(
                                            image: NetworkImage(ad.imageUrl),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: ad.imageUrl.isEmpty
                                      ? const Center(
                                          child: Icon(Icons.image,
                                              size: 50, color: Colors.grey))
                                      : null,
                                ),
                                const SizedBox(height: 8),
                                Text(ad.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                if (ad.description != null)
                                  Text(ad.description!,
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 14)),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBanner(AdModel ad) {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Colors.orange, Colors.deepOrangeAccent]),
        borderRadius: BorderRadius.circular(16),
        image: ad.imageUrl.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(ad.imageUrl),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.3), BlendMode.darken),
              )
            : null,
      ),
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ad.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                if (ad.description != null) ...[
                  const SizedBox(height: 8),
                  Text(ad.description!,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Colors.orange, Colors.deepOrangeAccent]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Text('오늘의 맛집을 찾아보세요!',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEventCard(String title, Color color) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
