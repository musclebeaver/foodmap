package site.beaverdeveloper.features.group;

import org.springframework.data.jpa.repository.JpaRepository;
import site.beaverdeveloper.domain.user.User;
import java.util.Optional;

public interface GroupRepository extends JpaRepository<Group, Long> {
    Optional<Group> findByInviteCode(String inviteCode);
    boolean existsByInviteCode(String inviteCode);
    boolean existsByName(String name);
    long countByCreator(User creator);
}
