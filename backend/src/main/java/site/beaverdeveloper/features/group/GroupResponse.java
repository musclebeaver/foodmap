package site.beaverdeveloper.features.group;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class GroupResponse {
    private Long id;
    private String name;
    private String inviteCode;
    private String creatorNickname;

    public static GroupResponse from(Group group) {
        return GroupResponse.builder()
                .id(group.getId())
                .name(group.getName())
                .inviteCode(group.getInviteCode())
                .creatorNickname(group.getCreator() != null ? group.getCreator().getNickname() : "Unknown")
                .build();
    }
}
