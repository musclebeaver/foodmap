package site.beaverdeveloper.features.auth;

import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
public class RegisterRequest {
    private String email;
    private String password;
    private String nickname;
    private String profileImage;
    private String provider; // LOCAL, KAKAO, NAVER
    private String providerId; // 소셜일 경우만
}
