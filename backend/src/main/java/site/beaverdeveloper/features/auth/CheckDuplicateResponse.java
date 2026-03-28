package site.beaverdeveloper.features.auth;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
@AllArgsConstructor
public class CheckDuplicateResponse {
    private boolean isEmailDuplicate;
    private boolean isNicknameDuplicate;
}
