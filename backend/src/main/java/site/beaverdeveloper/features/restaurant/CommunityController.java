package site.beaverdeveloper.features.restaurant;

import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import site.beaverdeveloper.domain.user.User;
import java.util.List;

@RestController
@RequestMapping("/api/v1/community")
@RequiredArgsConstructor
public class CommunityController {

    private final RestaurantService restaurantService;

    @GetMapping("/restaurants")
    public List<RestaurantResponse> getRestaurants(@RequestParam(required = false) String category) {
        return restaurantService.getRestaurants(category);
    }

    @PostMapping("/restaurants")
    public Restaurant registerRestaurant(
            @RequestBody RestaurantRequest request,
            @AuthenticationPrincipal User user) {
        return restaurantService.registerRestaurant(
                request.getName(),
                request.getAddress(),
                request.getCategory(),
                user
        );
    }
}
