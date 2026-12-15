import type { MetadataRoute } from 'next';

export const dynamic = 'force-static';

import { allRouteIds } from '@/lib/catalog';

const SITE = 'https://focustrail-web.pages.dev';

export default function sitemap(): MetadataRoute.Sitemap {
  const routes = allRouteIds().map((id) => ({
    url: `${SITE}/routes/${id}/`,
    changeFrequency: 'monthly' as const,
    priority: 0.7,
  }));
  return [
    { url: `${SITE}/`, changeFrequency: 'weekly', priority: 1 },
    { url: `${SITE}/privacy/`, changeFrequency: 'yearly', priority: 0.2 },
    { url: `${SITE}/terms/`, changeFrequency: 'yearly', priority: 0.2 },
    ...routes,
  ];
}