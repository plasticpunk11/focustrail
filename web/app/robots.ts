import type { MetadataRoute } from 'next';

export const dynamic = 'force-static';

const SITE = 'https://focustrail-web.pages.dev';

export default function robots(): MetadataRoute.Robots {
  return {
    rules: [{ userAgent: '*', allow: '/', disallow: ['/app/'] }],
    sitemap: `${SITE}/sitemap.xml`,
    host: SITE,
  };
}