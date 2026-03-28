import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:client/features/auth/data/auth_repository.dart';

class RewardedAdService {
  final Ref ref;
  RewardedAd? _rewardedAd;
  bool _isLoaded = false;

  RewardedAdService(this.ref);

  void loadAd() {
    if (kIsWeb) return;

    // 프리미엄 유저라면 광고 로드 필요 없음
    final user = ref.read(authProvider).valueOrNull;
    if (user != null && user.isPremium) return;

    final adUnitId = defaultTargetPlatform == TargetPlatform.android
        ? (dotenv.env['ADMOB_ANDROID_REWARDED_ID'] ??
            'ca-app-pub-3940256099942544/5224354917')
        : (dotenv.env['ADMOB_IOS_REWARDED_ID'] ??
            'ca-app-pub-3940256099942544/1712485313');

    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoaded = true;
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed to load: $error');
          _isLoaded = false;
        },
      ),
    );
  }

  void showRewardAd({required Function onRewardEarned}) {
    if (!_isLoaded || _rewardedAd == null) {
      loadAd();
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isLoaded = false;
        loadAd(); // 다음 보상을 위해 미리 로드
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _isLoaded = false;
        loadAd();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) async {
        // 백엔드에 보상 요청
        try {
          await ref.read(authRepositoryProvider).socialLogin(
              // 임시: 보상 API 별도 필요하나 기존 구조 활용 가능성 검토
              // 실제로는 별도 보상 API 호출
              );
          // 실제 구현: repository.claimReward()
          onRewardEarned();
        } catch (e) {
          debugPrint('Reward claiming error: $e');
        }
      },
    );
  }
}

final rewardedAdServiceProvider = Provider((ref) => RewardedAdService(ref));
