package site.beaverdeveloper.features.restaurant;

import jakarta.persistence.*;
import lombok.*;
import site.beaverdeveloper.domain.user.User;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.LocalDateTime;

@Entity
@Table(name = "restaurants")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EntityListeners(AuditingEntityListener.class)
public class Restaurant {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    private String address;

    @Column(name = "image_url")
    private String imageUrl;

    private String category; // 한식, 일식, 중식, 양식, 카페, 기타

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "creator_id")
    private User creator;

    @CreatedDate
    @Column(updatable = false)
    private LocalDateTime createdAt;
}
