package site.beaverdeveloper.features.ad;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface AdRepository extends JpaRepository<Advertisement, Long> {
    List<Advertisement> findAllByActiveOrderByPriorityDesc(boolean active);
}
