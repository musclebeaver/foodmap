package site.beaverdeveloper.features.ad;

import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AdResponse {
    private Long id;
    private String title;
    private String description;
    private String imageUrl;
    private String linkUrl;
    private String adType;

    public static AdResponse from(Advertisement ad) {
        return AdResponse.builder()
                .id(ad.getId())
                .title(ad.getTitle())
                .description(ad.getDescription())
                .imageUrl(ad.getImageUrl())
                .linkUrl(ad.getLinkUrl())
                .adType(ad.getAdType().name())
                .build();
    }
}
