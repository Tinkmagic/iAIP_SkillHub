package com.iflytek.skillhub.controller.portal;

import com.iflytek.skillhub.controller.BaseApiController;
import com.iflytek.skillhub.dto.ApiResponse;
import com.iflytek.skillhub.dto.ApiResponseFactory;
import com.iflytek.skillhub.dto.SiteStatsResponse;
import com.iflytek.skillhub.service.StatsAppService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Public stats endpoint for landing page statistics.
 */
@RestController
@RequestMapping({"/api/v1", "/api/web"})
public class StatsController extends BaseApiController {

    private final StatsAppService statsAppService;

    public StatsController(StatsAppService statsAppService, ApiResponseFactory responseFactory) {
        super(responseFactory);
        this.statsAppService = statsAppService;
    }

    @GetMapping("/stats")
    public ApiResponse<SiteStatsResponse> getSiteStats() {
        return ok("response.success.read", statsAppService.getSiteStats());
    }
}
