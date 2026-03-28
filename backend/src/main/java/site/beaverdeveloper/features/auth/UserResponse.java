package site.beaverdeveloper.features.auth;

import lombok.Builder;
import lombok.Getter;
import site.beaverdeveloper.domain.user.User;

@Getter
@Builder
public class UserResponse {
    private Long userId;
    private String email;
    private String nickname;
    private String profileImage;
    private String provider;
    private String role;

    public static UserResponse from(User user) {
        return UserResponse.builder()
                .userId(user.getUserId())
                .email(user.getEmail())
                .nickname(user.getNickname())
                .profileImage(user.getProfileImage())
                .provider(user.getProvider().name())
                .role(user.getRole().name())
                .build();
    }
}
