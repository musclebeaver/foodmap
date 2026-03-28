package site.beaverdeveloper.features.ad;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdService {
    private final AdRepository adRepository;

    public List<AdResponse> getActiveAds() {
        return adRepository.findAllByActiveOrderByPriorityDesc(true)
                .stream()
                .map(AdResponse::from)
                .collect(Collectors.toList());
    }
}
