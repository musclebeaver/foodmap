package site.beaverdeveloper.features.group;

import jakarta.persistence.*;
import lombok.*;
import site.beaverdeveloper.domain.user.User;

@Entity
@Table(name = "group_members")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class GroupMember {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id")
    private Group group;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private GroupRole role;

    // 그룹 내 권한 상세 설정 (플래그)
    @Builder.Default
    private boolean canRegisterRestaurant = true;

    @Builder.Default
    private boolean canDeleteRestaurant = false;

    @Builder.Default
    private boolean canWriteReview = true;
}
