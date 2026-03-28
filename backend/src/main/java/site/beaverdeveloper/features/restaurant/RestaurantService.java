package site.beaverdeveloper.features.restaurant;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import site.beaverdeveloper.domain.user.User;
import site.beaverdeveloper.domain.user.UserRole;

import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class RestaurantService {
    private final RestaurantRepository restaurantRepository;
    private static final int DAILY_LIMIT = 5;

    @Transactional(readOnly = true)
    public List<RestaurantResponse> getRestaurants(String category) {
        List<Restaurant> restaurants;
        if (category == null || category.isEmpty() || category.equals("전체")) {
            restaurants = restaurantRepository.findAllByOrderByCreatedAtDesc();
        } else {
            restaurants = restaurantRepository.findAllByCategoryOrderByCreatedAtDesc(category);
        }
        return restaurants.stream()
                .map(RestaurantResponse::from)
                .collect(Collectors.toList());
    }

    public Restaurant registerRestaurant(String name, String address, String category, User creator) {
        // 서비스 전체 권한 체크: 일반 유저(USER)인 경우 하루 등록 횟수 제한(5회)
        if (creator.getRole() == UserRole.USER) {
            LocalDateTime startOfToday = LocalDateTime.now().with(LocalTime.MIN);
            long todayCount = restaurantRepository.countByCreatorAndCreatedAtAfter(creator, startOfToday);
            
            if (todayCount >= DAILY_LIMIT) {
                throw new RuntimeException("일일 맛집 등록 횟수(5회)를 초과했습니다. 프리미엄 결제 시 무제한 이용 가능합니다.");
            }
        }

        // 결제 유저(PREMIUM) 및 관리자(ADMIN)는 제한 없이 등록 가능

        Restaurant restaurant = Restaurant.builder()
                .name(name)
                .address(address)
                .category(category)
                .creator(creator)
                .build();
        
        return restaurantRepository.save(restaurant);
    }
}
