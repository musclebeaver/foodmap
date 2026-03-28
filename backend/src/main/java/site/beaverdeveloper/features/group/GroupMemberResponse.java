package site.beaverdeveloper.features.group;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class GroupMemberResponse {
    private Long userId;
    private String nickname;
    private String email;
    private String role; // LEADER, MEMBER
    private boolean canRegisterRestaurant;
    private boolean canDeleteRestaurant;
    private boolean canWriteReview;

    public static GroupMemberResponse from(GroupMember gm) {
        return GroupMemberResponse.builder()
                .userId(gm.getUser().getUserId())
                .nickname(gm.getUser().getNickname())
                .email(gm.getUser().getEmail())
                .role(gm.getRole().name())
                .canRegisterRestaurant(gm.isCanRegisterRestaurant())
                .canDeleteRestaurant(gm.isCanDeleteRestaurant())
                .canWriteReview(gm.isCanWriteReview())
                .build();
    }
}
