package site.beaverdeveloper.features.group;

import jakarta.persistence.*;
import lombok.*;
import site.beaverdeveloper.domain.user.User;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;

@Entity
@Table(name = "group_restaurants", 
       uniqueConstraints = {@UniqueConstraint(columnNames = {"group_id", "naver_place_id"})})
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EntityListeners(AuditingEntityListener.class)
public class GroupRestaurant {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    private Group group;

    @Column(name = "naver_place_id", nullable = false)
    private String naverPlaceId; // 네이버 장소 고유 ID (또는 주소+이름 조합 등)

    @Column(nullable = false)
    private String name;

    private String address;
    private String roadAddress;
    
    private double latitude;
    private double longitude;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "registered_by")
    private User registeredBy;

    @CreatedDate
    @Column(updatable = false)
    private LocalDateTime createdAt;
}
