package site.beaverdeveloper.features.restaurant;

import lombok.Data;

@Data
public class RestaurantRequest {
    private String name;
    private String address;
    private String category;
}
