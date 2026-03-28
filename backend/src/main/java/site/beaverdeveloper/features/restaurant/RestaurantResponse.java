package site.beaverdeveloper.features.restaurant;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class RestaurantResponse {
    private Long id;
    private String name;
    private String address;
    private String imageUrl;
    private String category;
    private String creatorNickname;
    private String createdAt;

    public static RestaurantResponse from(Restaurant restaurant) {
        return RestaurantResponse.builder()
                .id(restaurant.getId())
                .name(restaurant.getName())
                .address(restaurant.getAddress())
                .imageUrl(restaurant.getImageUrl())
                .category(restaurant.getCategory())
                .creatorNickname(restaurant.getCreator() != null ? restaurant.getCreator().getNickname() : "Unknown")
                .createdAt(restaurant.getCreatedAt().toString())
                .build();
    }
}
