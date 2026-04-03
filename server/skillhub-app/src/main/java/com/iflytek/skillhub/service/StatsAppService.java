package com.iflytek.skillhub.service;

import com.iflytek.skillhub.domain.namespace.NamespaceRepository;
import com.iflytek.skillhub.domain.namespace.NamespaceStatus;
import com.iflytek.skillhub.domain.skill.SkillRepository;
import com.iflytek.skillhub.dto.SiteStatsResponse;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Aggregates site-wide statistics for the landing page.
 */
@Service
public class StatsAppService {

    private final SkillRepository skillRepository;
    private final NamespaceRepository namespaceRepository;

    public StatsAppService(SkillRepository skillRepository,
                           NamespaceRepository namespaceRepository) {
        this.skillRepository = skillRepository;
        this.namespaceRepository = namespaceRepository;
    }

    @Transactional(readOnly = true)
    @Cacheable(value = "site-stats", key = "'landing'", unless = "#result == null")
    public SiteStatsResponse getSiteStats() {
        long skillCount = skillRepository.count();
        long totalDownloads = skillRepository.sumAllDownloadCounts();
        long namespaceCount = namespaceRepository.countByStatus(NamespaceStatus.ACTIVE);
        return SiteStatsResponse.of(skillCount, totalDownloads, namespaceCount);
    }
}
