package site.beaverdeveloper.features.auth;

import lombok.Data;

@Data
public class SocialLoginRequest {
    private String email;
    private String nickname;
    private String profileImage;
    private String provider; // KAKAO, NAVER
    private String providerId;
}
