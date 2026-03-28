package site.beaverdeveloper.features.group;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface GroupRestaurantRepository extends JpaRepository<GroupRestaurant, Long> {
    List<GroupRestaurant> findAllByGroup(Group group);
    boolean existsByGroupAndNaverPlaceId(Group group, String naverPlaceId);
}
