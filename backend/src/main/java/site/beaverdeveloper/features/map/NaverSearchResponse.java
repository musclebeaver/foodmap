package site.beaverdeveloper.features.map;

import lombok.Data;
import java.util.List;

@Data
public class NaverSearchResponse {
    private List<Item> items;

    @Data
    public static class Item {
        private String title;
        private String link;
        private String category;
        private String description;
        private String telephone;
        private String address;
        private String roadAddress;
        private String mapx;
        private String mapy;
    }
}
