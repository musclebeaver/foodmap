package site.beaverdeveloper.features.auth;

import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import site.beaverdeveloper.domain.user.User;
import site.beaverdeveloper.domain.user.UserRepository;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserRepository userRepository;
    private final AuthService authService;

    @GetMapping("/me")
    public UserResponse getMe(@AuthenticationPrincipal String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        return UserResponse.from(user);
    }

    @PostMapping("/register")
    public TokenResponse register(@RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    public TokenResponse login(@RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/social-login")
    public TokenResponse socialLogin(@RequestBody SocialLoginRequest request) {
        return authService.socialLogin(request);
    }

    @PostMapping("/check-duplicate")
    public CheckDuplicateResponse checkDuplicate(@RequestBody CheckDuplicateRequest request) {
        return authService.checkDuplicate(request);
    }

    @PostMapping("/reward-extra")
    public void rewardExtra(@AuthenticationPrincipal String email) {
        authService.rewardExtraRestaurant(email);
    }
}
