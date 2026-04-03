package com.iflytek.skillhub.dto;

/**
 * Site-wide statistics displayed on the landing page.
 */
public record SiteStatsResponse(
        long skillCount,
        long totalDownloads,
        long namespaceCount
) {
    public static SiteStatsResponse of(long skillCount, long totalDownloads, long namespaceCount) {
        return new SiteStatsResponse(skillCount, totalDownloads, namespaceCount);
    }
}
