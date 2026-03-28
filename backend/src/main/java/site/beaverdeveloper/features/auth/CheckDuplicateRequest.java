package site.beaverdeveloper.features.auth;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
@AllArgsConstructor
public class CheckDuplicateRequest {
    private String email;
    private String nickname;
}
