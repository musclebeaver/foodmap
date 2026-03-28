package site.beaverdeveloper.features.group;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import site.beaverdeveloper.domain.user.User;
import site.beaverdeveloper.domain.user.UserRepository;

import java.util.List;
import java.util.Random;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional
public class GroupService {
    private final GroupRepository groupRepository;
    private static final String CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    private static final int CODE_LENGTH = 6;
    private final Random random = new Random();

    private final GroupMemberRepository groupMemberRepository;
    private final GroupRestaurantRepository groupRestaurantRepository;
    private final UserRepository userRepository;

    public GroupResponse joinGroup(String inviteCode, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));

        Group group = groupRepository.findByInviteCode(inviteCode)
                .orElseThrow(() -> new RuntimeException("유효하지 않은 초대 코드입니다."));

        // 이미 가입된 멤버인지 확인
        if (groupMemberRepository.findByGroupAndUser(group, user).isPresent()) {
            throw new RuntimeException("이미 해당 그룹의 멤버입니다.");
        }

        // 기본 MEMBER 권한으로 가입 (보기 권한 위주)
        GroupMember newMember = GroupMember.builder()
                .group(group)
                .user(user)
                .role(GroupRole.MEMBER)
                .canRegisterRestaurant(false) // 초기에는 보기 권한만 부여
                .canDeleteRestaurant(false)
                .canWriteReview(true) // 리뷰는 기본 허용
                .build();
        groupMemberRepository.save(newMember);

        return GroupResponse.from(group);
    }

    public GroupResponse createGroup(String name, String email) {
        log.info("Creating group: {} for user: {}", name, email);
        User creator = userRepository.findByEmail(email)
                .orElseThrow(() -> {
                    log.error("User not found for email: {}", email);
                    return new RuntimeException("사용자를 찾을 수 없습니다.");
                });

        // 1. 그룹 이름 중복 체크
        if (groupRepository.existsByName(name)) {
            throw new RuntimeException("이미 존재하는 그룹 이름입니다.");
        }

        // 2. 권한별 그룹 생성 개수 제한 (일반 유저 최대 1개)
        if (creator.getRole() == site.beaverdeveloper.domain.user.UserRole.USER) {
            long createdCount = groupRepository.countByCreator(creator);
            if (createdCount >= 1) {
                throw new RuntimeException("일반 회원은 최대 1개의 그룹만 생성할 수 있습니다. 프리미엄 결제 시 무제한 생성이 가능합니다.");
            }
        }

        String inviteCode = generateUniqueInviteCode();
        Group group = Group.builder()
                .name(name)
                .inviteCode(inviteCode)
                .creator(creator)
                .build();
        Group savedGroup = groupRepository.save(group);

        // 그룹장(LEADER) 권한으로 멤버 등록
        GroupMember leader = GroupMember.builder()
                .group(savedGroup)
                .user(creator)
                .role(GroupRole.LEADER)
                .canRegisterRestaurant(true)
                .canDeleteRestaurant(true)
                .canWriteReview(true)
                .build();
        groupMemberRepository.save(leader);

        return GroupResponse.from(savedGroup);
    }

    @Transactional(readOnly = true)
    public List<GroupResponse> getMyGroups(String email, String name) {
        log.info("Fetching groups for user: {} with search name: {}", email, name);
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));

        // 내가 멤버로 참여 중인 그룹들만 필터링하여 가져옴
        return groupMemberRepository.findAllByUser(user).stream()
                .map(GroupMember::getGroup)
                .filter(group -> name == null || name.trim().isEmpty() || 
                        group.getName().toLowerCase().contains(name.toLowerCase()))
                .map(GroupResponse::from)
                .collect(Collectors.toList());
    }

    public void updateMemberPermission(Long groupId, Long targetUserId, String email, boolean canReg, boolean canDel, boolean canRev) {
        User requestor = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));
        Group group = groupRepository.findById(groupId)
                .orElseThrow(() -> new RuntimeException("그룹을 찾을 수 없습니다."));

        // 요청자가 그룹장인지 확인
        GroupMember requestorMember = groupMemberRepository.findByGroupAndUser(group, requestor)
                .orElseThrow(() -> new RuntimeException("그룹 멤버가 아닙니다."));

        if (requestorMember.getRole() != GroupRole.LEADER) {
            throw new RuntimeException("그룹장만 권한을 수정할 수 있습니다.");
        }

        // 대상 멤버 권한 수정
        User targetUser = User.builder().userId(targetUserId).build(); // 간소화된 객체 생성
        GroupMember targetMember = groupMemberRepository.findByGroupAndUser(group, targetUser)
                .orElseThrow(() -> new RuntimeException("대상을 찾을 수 없습니다."));

        targetMember.setCanRegisterRestaurant(canReg);
        targetMember.setCanDeleteRestaurant(canDel);
        targetMember.setCanWriteReview(canRev);
    }

    @Transactional(readOnly = true)
    public List<GroupMemberResponse> getGroupMembers(Long groupId, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));
        Group group = groupRepository.findById(groupId)
                .orElseThrow(() -> new RuntimeException("그룹을 찾을 수 없습니다."));

        // 내가 멤버인지 확인
        groupMemberRepository.findByGroupAndUser(group, user)
                .orElseThrow(() -> new RuntimeException("멤버 목록을 볼 권한이 없습니다."));

        return groupMemberRepository.findAllByGroup(group).stream()
                .map(GroupMemberResponse::from)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<GroupRestaurantResponse> getGroupRestaurants(Long groupId, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));
        Group group = groupRepository.findById(groupId)
                .orElseThrow(() -> new RuntimeException("그룹을 찾을 수 없습니다."));

        // 그룹 멤버인지 확인
        groupMemberRepository.findByGroupAndUser(group, user)
                .orElseThrow(() -> new RuntimeException("해당 그룹의 맛집을 볼 권한이 없습니다."));

        return groupRestaurantRepository.findAllByGroup(group).stream()
                .map(GroupRestaurantResponse::from)
                .collect(Collectors.toList());
    }

    public GroupRestaurantResponse registerRestaurantToGroup(Long groupId, GroupRestaurantRequest request, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("사용자를 찾을 수 없습니다."));

        Group group = groupRepository.findById(groupId)
                .orElseThrow(() -> new RuntimeException("그룹을 찾을 수 없습니다."));

        // 그룹 멤버 권한 확인
        GroupMember member = groupMemberRepository.findByGroupAndUser(group, user)
                .orElseThrow(() -> new RuntimeException("그룹 멤버가 아닙니다."));

        if (!member.isCanRegisterRestaurant()) {
            throw new RuntimeException("맛집 등록 권한이 없습니다.");
        }

        // 중복 체크 (Unique Key: group_id + naver_place_id)
        if (groupRestaurantRepository.existsByGroupAndNaverPlaceId(group, request.getNaverPlaceId())) {
            throw new RuntimeException("이미 그룹에 등록된 맛집입니다.");
        }

        GroupRestaurant groupRestaurant = GroupRestaurant.builder()
                .group(group)
                .naverPlaceId(request.getNaverPlaceId())
                .name(request.getName())
                .address(request.getAddress())
                .roadAddress(request.getRoadAddress())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .registeredBy(user)
                .build();

        GroupRestaurant saved = groupRestaurantRepository.save(groupRestaurant);
        return GroupRestaurantResponse.from(saved);
    }

    private String generateUniqueInviteCode() {
        String code;
        do {
            StringBuilder sb = new StringBuilder(CODE_LENGTH);
            for (int i = 0; i < CODE_LENGTH; i++) {
                sb.append(CHARS.charAt(random.nextInt(CHARS.length())));
            }
            code = sb.toString();
        } while (groupRepository.existsByInviteCode(code));
        return code;
    }
}
