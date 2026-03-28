package site.beaverdeveloper.features.group;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api/v1/groups")
@RequiredArgsConstructor
public class GroupController {

    private final GroupService groupService;

    @GetMapping
    public List<GroupResponse> getMyGroups(@RequestParam(required = false) String name) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return groupService.getMyGroups(email, name);
    }

    @PostMapping
    public GroupResponse createGroup(@RequestBody GroupCreateRequest request) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        log.info("Group create request received - Name: {}, Email: {}", request.getName(), email);
        return groupService.createGroup(request.getName(), email);
    }

    @PostMapping("/join")
    public GroupResponse joinGroup(@RequestBody GroupJoinRequest request) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return groupService.joinGroup(request.getInviteCode(), email);
    }

    @GetMapping("/{groupId}/restaurants")
    public List<GroupRestaurantResponse> getGroupRestaurants(@PathVariable Long groupId) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return groupService.getGroupRestaurants(groupId, email);
    }

    @PostMapping("/{groupId}/restaurants")
    public GroupRestaurantResponse registerRestaurant(
            @PathVariable Long groupId,
            @RequestBody GroupRestaurantRequest request) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return groupService.registerRestaurantToGroup(groupId, request, email);
    }

    @PatchMapping("/{groupId}/members/{userId}/permissions")
    public void updatePermissions(
            @PathVariable Long groupId,
            @PathVariable Long userId,
            @RequestBody MemberPermissionRequest request) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        groupService.updateMemberPermission(
                groupId,
                userId,
                email,
                request.isCanRegisterRestaurant(),
                request.isCanDeleteRestaurant(),
                request.isCanWriteReview()
        );
    }
}
