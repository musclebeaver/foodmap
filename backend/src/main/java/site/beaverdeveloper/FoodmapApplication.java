package site.beaverdeveloper;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@EnableJpaAuditing
@SpringBootApplication
public class FoodmapApplication {

    public static void main(String[] args) {
        SpringApplication.run(FoodmapApplication.class, args);
    }

}
