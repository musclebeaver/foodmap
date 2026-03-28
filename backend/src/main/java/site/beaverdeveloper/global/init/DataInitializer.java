package site.beaverdeveloper.global.init;

import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import site.beaverdeveloper.features.ad.AdRepository;
import site.beaverdeveloper.features.ad.Advertisement;

@Component
@RequiredArgsConstructor
public class DataInitializer implements CommandLineRunner {

    private final AdRepository adRepository;

    @Override
    public void run(String... args) {
        if (adRepository.count() == 0) {
            // 메인 배너 광고
            adRepository.save(Advertisement.builder()
                    .title("오늘의 추천 맛집!")
                    .description("친구 초대하면 스타벅스 기프티콘 증정")
                    .imageUrl("https://images.unsplash.com/photo-1504674900247-0877df9cc836")
                    .adType(Advertisement.AdType.BANNER)
                    .priority(10)
                    .active(true)
                    .build());

            // 이벤트 광고
            adRepository.save(Advertisement.builder()
                    .title("신규 가입 쿠폰팩")
                    .description("지금 가입하면 1만원 할인")
                    .imageUrl("")
                    .adType(Advertisement.AdType.EVENT)
                    .priority(5)
                    .active(true)
                    .build());

            // 매거진 광고
            adRepository.save(Advertisement.builder()
                    .title("[AD] 성수동 핫플 카페 Best 5")
                    .description("지금 방문하면 아메리카노 1+1")
                    .imageUrl("https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb")
                    .adType(Advertisement.AdType.MAGAZINE)
                    .priority(1)
                    .active(true)
                    .build());
        }
    }
}
