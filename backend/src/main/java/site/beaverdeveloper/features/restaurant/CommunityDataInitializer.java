package site.beaverdeveloper.features.restaurant;

import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import site.beaverdeveloper.domain.user.User;
import site.beaverdeveloper.domain.user.UserRepository;

@Component
@RequiredArgsConstructor
public class CommunityDataInitializer implements CommandLineRunner {

    private final RestaurantRepository restaurantRepository;
    private final UserRepository userRepository;

    @Override
    public void run(String... args) {
        if (restaurantRepository.count() == 0) {
            User admin = userRepository.findAll().stream().findFirst().orElse(null);
            
            String[][] data = {
                {"잠실 삼계탕", "서울 송파구 잠실동 123", "한식", "https://images.unsplash.com/photo-1598514982205-f36b96d1e8d4"},
                {"스시 초밥왕", "서울 송파구 잠실동 456", "일식", "https://images.unsplash.com/photo-1579871494447-9811cf80d66c"},
                {"칭챙총 짜장면", "서울 송파구 신천동 789", "중식", "https://images.unsplash.com/photo-158503222665a-719926f070ef"},
                {"파스타 천국", "서울 송파구 가락동 101", "양식", "https://images.unsplash.com/photo-1546548970-71785318a17b"},
                {"카페 블루웨일", "서울 송파구 석촌동 202", "카페", "https://images.unsplash.com/photo-1509042239860-f550ce710b93"},
                {"기타 간식거리", "서울 송파구 방이동 303", "기타", "https://images.unsplash.com/photo-1551024506-0bccd828d307"}
            };

            for (String[] item : data) {
                restaurantRepository.save(Restaurant.builder()
                        .name(item[0])
                        .address(item[1])
                        .category(item[2])
                        .imageUrl(item[3])
                        .creator(admin)
                        .build());
            }
        }
    }
}
