package site.beaverdeveloper.global.security.oauth2;

import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.client.userinfo.DefaultOAuth2UserService;
import org.springframework.security.oauth2.client.userinfo.OAuth2UserRequest;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import site.beaverdeveloper.domain.user.AuthProvider;
import site.beaverdeveloper.domain.user.User;
import site.beaverdeveloper.domain.user.UserRepository;

import java.util.Map;

@Service
@RequiredArgsConstructor
public class CustomOAuth2UserService extends DefaultOAuth2UserService {

    private final UserRepository userRepository;

    @Override
    @Transactional
    public OAuth2User loadUser(OAuth2UserRequest userRequest) throws OAuth2AuthenticationException {
        OAuth2User oAuth2User = super.loadUser(userRequest);

        String registrationId = userRequest.getClientRegistration().getRegistrationId();
        AuthProvider provider = AuthProvider.valueOf(registrationId.toUpperCase());
        Map<String, Object> attributes = oAuth2User.getAttributes();

        OAuth2UserInfo userInfo = switch (provider) {
            case KAKAO -> new KakaoUserInfo(attributes);
            case NAVER -> new NaverUserInfo(attributes);
            default -> throw new OAuth2AuthenticationException("Unsupported provider: " + registrationId);
        };

        User user = saveOrUpdate(userInfo);

        return oAuth2User; // 기본 OAuth2User 반환 (필요시 커스텀 가능)
    }

    private User saveOrUpdate(OAuth2UserInfo userInfo) {
        User user = userRepository.findByProviderAndProviderId(userInfo.getProvider(), userInfo.getId())
                .map(entity -> {
                    entity.updateProfile(userInfo.getName(), userInfo.getImageUrl());
                    return entity;
                })
                .orElseGet(() -> {
                    String email = userInfo.getEmail();
                    if (email == null) {
                        // 이메일 권한이 없을 경우 임시 이메일 생성
                        // provider_providerId@temp.com 형식
                        email = userInfo.getProvider().name().toLowerCase() + "_" + userInfo.getId() + "@temp.com";
                    }
                    return User.builder()
                        .email(email)
                        .nickname(userInfo.getName() != null ? userInfo.getName() : "User")
                        .provider(userInfo.getProvider())
                        .providerId(userInfo.getId())
                        .profileImage(userInfo.getImageUrl())
                        .build();
                });

        return userRepository.save(user);
    }
}
