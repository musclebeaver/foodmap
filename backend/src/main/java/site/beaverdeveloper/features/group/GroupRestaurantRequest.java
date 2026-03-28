package site.beaverdeveloper.features.group;

import lombok.Data;

@Data
public class GroupRestaurantRequest {
    private String naverPlaceId;
    private String name;
    private String address;
    private String roadAddress;
    private double latitude;
    private double longitude;
}
