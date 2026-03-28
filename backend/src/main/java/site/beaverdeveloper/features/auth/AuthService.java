package site.beaverdeveloper.features.auth;

import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import site.beaverdeveloper.domain.user.AuthProvider;
import site.beaverdeveloper.domain.user.User;
import site.beaverdeveloper.domain.user.UserRepository;
import site.beaverdeveloper.domain.user.UserRole;
import site.beaverdeveloper.global.security.JwtTokenProvider;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider tokenProvider;

    @Transactional
    public TokenResponse register(RegisterRequest request) {
        if (userRepository.findByEmail(request.getEmail()).isPresent()) {
            throw new RuntimeException("Email already exists");
        }

        User user = User.builder()
                .email(request.getEmail())
                .password(request.getPassword() != null ? passwordEncoder.encode(request.getPassword()) : null)
                .nickname(request.getNickname())
                .profileImage(request.getProfileImage())
                .provider(AuthProvider.valueOf(request.getProvider().toUpperCase()))
                .providerId(request.getProviderId())
                .role(site.beaverdeveloper.domain.user.UserRole.USER) // 회원가입 시 기본 권한 USER 부여
                .build();

        User savedUser = userRepository.save(user);

        String token = tokenProvider.createToken(savedUser.getEmail());
        return TokenResponse.builder()
                .accessToken(token)
                .grantType("Bearer")
                .build();
    }

    @Transactional
    public TokenResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("등록되지 않은 이메일입니다."));

        // 계정 잠금 확인
        if (user.isLocked()) {
            throw new RuntimeException("비밀번호 5회 실패로 계정이 잠겼습니다. 30분 후에 다시 시도해주세요.");
        }

        if (user.getProvider() != AuthProvider.LOCAL) {
            throw new RuntimeException(user.getProvider() + " 계정으로 로그인해주세요.");
        }

        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            user.incrementFailedAttempts();
            userRepository.save(user);
            int remaining = 5 - user.getFailedLoginAttempts();
            if (remaining > 0) {
                throw new RuntimeException("비밀번호가 일치하지 않습니다. (남은 횟수: " + remaining + "회)");
            } else {
                throw new RuntimeException("비밀번호 5회 실패로 계정이 30분간 잠깁니다.");
            }
        }

        // 로그인 성공 시 실패 횟수 초기화
        user.resetFailedAttempts();
        userRepository.save(user);

        String token = tokenProvider.createToken(user.getEmail());
        return TokenResponse.builder()
                .accessToken(token)
                .grantType("Bearer")
                .build();
    }

    @Transactional
    public TokenResponse socialLogin(SocialLoginRequest request) {
        // 이미 가입된 유저인지 확인
        Optional<User> userOptional = userRepository.findByEmail(request.getEmail());
        User user;

        if (userOptional.isPresent()) {
            user = userOptional.get();
            // 소셜 정보가 바뀌었을 수 있으므로 업데이트 (선택 사항)
            user.updateProfile(request.getNickname(), request.getProfileImage());
        } else {
            // 신규 소셜 유저 생성
            user = User.builder()
                    .email(request.getEmail())
                    .nickname(request.getNickname())
                    .profileImage(request.getProfileImage())
                    .provider(AuthProvider.valueOf(request.getProvider().toUpperCase()))
                    .providerId(request.getProviderId())
                    .role(UserRole.USER)
                    .build();
        }

        User savedUser = userRepository.save(user);
        String token = tokenProvider.createToken(savedUser.getEmail());

        return TokenResponse.builder()
                .accessToken(token)
                .grantType("Bearer")
                .build();
    }

    @Transactional(readOnly = true)
    public CheckDuplicateResponse checkDuplicate(CheckDuplicateRequest request) {
        boolean isEmailDuplicate = false;
        if (request.getEmail() != null) {
            isEmailDuplicate = userRepository.findByEmail(request.getEmail()).isPresent();
        }

        // 닉네임 중복 체크는 현재 UserRepository에 메소드가 없으므로 필요 시 추가
        // 여기서는 이메일 중복만 체크하거나 닉네임 중복 로직을 추가해야 함.
        // UserRepository에 findByNickname 추가 필요
        boolean isNicknameDuplicate = false;

        return CheckDuplicateResponse.builder()
                .isEmailDuplicate(isEmailDuplicate)
                .isNicknameDuplicate(isNicknameDuplicate)
                .build();
    }

    @Transactional
    public void rewardExtraRestaurant(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));
        user.addExtraRestaurantCount(1); // 광고 시청 시 1회 추가
        userRepository.save(user);
    }
}
