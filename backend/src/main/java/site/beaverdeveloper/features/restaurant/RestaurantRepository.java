package site.beaverdeveloper.features.restaurant;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface RestaurantRepository extends JpaRepository<Restaurant, Long> {
    List<Restaurant> findAllByCategoryOrderByCreatedAtDesc(String category);
    List<Restaurant> findAllByOrderByCreatedAtDesc();
    long countByCreatorAndCreatedAtAfter(site.beaverdeveloper.domain.user.User creator, java.time.LocalDateTime start);
}
