package site.beaverdeveloper.features.group;

import lombok.Data;

@Data
public class MemberPermissionRequest {
    private boolean canRegisterRestaurant;
    private boolean canDeleteRestaurant;
    private boolean canWriteReview;
}
