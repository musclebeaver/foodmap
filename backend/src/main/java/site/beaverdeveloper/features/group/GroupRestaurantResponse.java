package site.beaverdeveloper.features.group;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class GroupRestaurantResponse {
    private Long id;
    private String naverPlaceId;
    private String name;
    private String address;
    private String roadAddress;
    private double latitude;
    private double longitude;
    private String registeredByNickname;

    public static GroupRestaurantResponse from(GroupRestaurant gr) {
        return GroupRestaurantResponse.builder()
                .id(gr.getId())
                .naverPlaceId(gr.getNaverPlaceId())
                .name(gr.getName())
                .address(gr.getAddress())
                .roadAddress(gr.getRoadAddress())
                .latitude(gr.getLatitude())
                .longitude(gr.getLongitude())
                .registeredByNickname(gr.getRegisteredBy() != null ? gr.getRegisteredBy().getNickname() : "Unknown")
                .build();
    }
}
