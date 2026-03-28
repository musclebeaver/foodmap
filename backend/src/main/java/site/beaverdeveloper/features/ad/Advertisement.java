package site.beaverdeveloper.features.ad;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "advertisements")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Advertisement {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;

    private String description;

    @Column(name = "image_url", nullable = false)
    private String imageUrl;

    @Column(name = "link_url")
    private String linkUrl;

    @Column(name = "ad_type")
    @Enumerated(EnumType.STRING)
    private AdType adType;

    private int priority;

    private boolean active;

    public enum AdType {
        BANNER, EVENT, MAGAZINE
    }
}
