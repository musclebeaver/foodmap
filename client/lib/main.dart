import 'package:client/core/router/router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 환경 변수 로드
  await dotenv.load(fileName: ".env");

  // AdMob 초기화
  await MobileAds.instance.initialize();

  // Naver Map SDK 초기화 (모바일 환경에서만 실행)
  if (!kIsWeb) {
    await NaverMapSdk.instance.initialize(
      clientId: dotenv.env['NAVER_MAP_CLIENT_ID'] ?? '',
      onAuthFailed: (error) {
        debugPrint("Naver Map Auth Failed: $error");
      },
    );
  }

  // Kakao SDK 초기화
  KakaoSdk.init(nativeAppKey: dotenv.env['KAKAO_NATIVE_APP_KEY'] ?? '');

  // 키 해시 확인 로직 (개발 단계 로그 출력)
  try {
    String keyHash = await KakaoSdk.origin;
    debugPrint('Kakao KeyHash: $keyHash');
  } catch (e) {
    debugPrint('Kakao KeyHash Error: $e');
  }

  runApp(
    const ProviderScope(
      child: MainApp(),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Gourmet Map',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
      ),
      routerConfig: router,
    );
  }
}
