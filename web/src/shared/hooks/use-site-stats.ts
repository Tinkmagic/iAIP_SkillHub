import { useQuery } from '@tanstack/react-query'
import { fetchJson, WEB_API_PREFIX } from '@/api/client'

export interface SiteStats {
  skillCount: number
  totalDownloads: number
  namespaceCount: number
}

async function getSiteStats(): Promise<SiteStats> {
  const response = await fetchJson<{ data: SiteStats }>(`${WEB_API_PREFIX}/stats`)
  return response.data
}

export function useSiteStats() {
  return useQuery({
    queryKey: ['site-stats'],
    queryFn: getSiteStats,
    staleTime: 5 * 60 * 1000, // 5 minutes
    gcTime: 10 * 60 * 1000, // 10 minutes
  })
}
