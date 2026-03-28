package site.beaverdeveloper.domain.user;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "users")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@EntityListeners(AuditingEntityListener.class)
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long userId;

    @Column(unique = true, nullable = false)
    private String email;

    private String password; // 일반 로그인용

    @Column(nullable = false)
    private String nickname;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AuthProvider provider;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private UserRole role;

    private String providerId; // 소셜 로그인용 (일반 로그인은 null 가능)

    private String profileImage;

    @Column(name = "extra_restaurant_count")
    private int extraRestaurantCount = 0;

    @Column(name = "failed_login_attempts")
    private int failedLoginAttempts;

    @Column(name = "locked_until")
    private LocalDateTime lockedUntil;

    @CreatedDate
    @Column(updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public User(Long userId, String email, String password, String nickname, AuthProvider provider, String providerId, String profileImage, UserRole role) {
        this.userId = userId;
        this.email = email;
        this.password = password;
        this.nickname = nickname;
        this.provider = provider;
        this.providerId = providerId;
        this.profileImage = profileImage;
        this.role = (role != null) ? role : UserRole.USER;
        this.failedLoginAttempts = 0;
    }

    public void incrementFailedAttempts() {
        this.failedLoginAttempts++;
        if (this.failedLoginAttempts >= 5) {
            this.lockedUntil = LocalDateTime.now().plusMinutes(30);
        }
    }

    public void resetFailedAttempts() {
        this.failedLoginAttempts = 0;
        this.lockedUntil = null;
    }

    public boolean isLocked() {
        if (this.lockedUntil == null) return false;
        return this.lockedUntil.isAfter(LocalDateTime.now());
    }

    public void upgradeToPremium() {
        this.role = UserRole.PREMIUM;
        this.extraRestaurantCount = 0; // 프리미엄은 개수 제한이 없으므로 초기화
    }

    public boolean canAddRestaurant(long currentCount) {
        if (isPremium()) return true;
        return currentCount < (5 + extraRestaurantCount); // 기본 5회 + 리워드 획득분
    }

    public boolean canCreateGroup(long currentCount) {
        if (isPremium()) return true;
        return currentCount < (1 + (extraRestaurantCount / 5)); // 그룹은 좀 더 엄격하게 제한 (예시)
    }

    public boolean isPremium() {
        return this.role == UserRole.PREMIUM || this.role == UserRole.ADMIN;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public void updateProfile(String nickname, String profileImage) {
        this.nickname = nickname;
        this.profileImage = profileImage;
    }

    public void addExtraRestaurantCount(int count) {
        this.extraRestaurantCount += count;
    }

    public void useExtraRestaurantCount() {
        if (this.extraRestaurantCount > 0) {
            this.extraRestaurantCount--;
        }
    }
}
