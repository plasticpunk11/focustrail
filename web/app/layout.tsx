import type { Metadata } from 'next';
import './globals.css';
import './p2.css';
import AnalyticsInit from '@/components/AnalyticsInit';
import { ogCardUrl } from '@/lib/og';

const defaultOg = ogCardUrl('default');
const ogImages = defaultOg
  ? [{ url: defaultOg, width: 1200, height: 630 }]
  : [{ url: '/img/hero-3d.webp', width: 1440, height: 1012 }];
const cfToken = process.env.NEXT_PUBLIC_CF_ANALYTICS_TOKEN;

export const metadata: Metadata = {
  metadataBase: new URL('https://focustrail-web.pages.dev'),
  title: {
    default: 'FocusTrail · 用专注走完一段真实山脊',
    template: '%s · FocusTrail',
  },
  description:
    '点击即开、免下载。真 3D 地形、真实山脊线路，把一段徒步拆成可专注的里程，一步一步走到终点。',
  applicationName: 'FocusTrail',
  alternates: { canonical: '/' },
  openGraph: {
    siteName: 'FocusTrail',
    type: 'website',
    locale: 'zh_CN',
    title: 'FocusTrail · 用专注走完一段真实山脊',
    description: '真 3D 地形 + 真实山脊路线，把徒步拆成可专注的里程。免下载体验。',
    images: ogImages,
  },
  twitter: {
    card: 'summary_large_image',
    title: 'FocusTrail · 用专注走完一段真实山脊',
    description: '真 3D 地形 + 真实山脊路线，把徒步拆成可专注的里程。免下载体验。',
    images: [ogImages[0].url],
  },
  icons: { icon: '/icon.svg' },
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="zh-CN">
      <head>
        <meta name="theme-color" content="#f4f4f2" />
        <link rel="stylesheet" href="/fonts/fonts.css" />
        <link rel="preload" href="/fonts/jakarta-600.woff2" as="font" type="font/woff2" crossOrigin="anonymous" />
        {cfToken && (
          <script
            defer
            src="https://static.cloudflareinsights.com/beacon.min.js"
            data-cf-beacon={JSON.stringify({ token: cfToken })}
          />
        )}
      </head>
      <body>
        <AnalyticsInit />
        {children}
      </body>
    </html>
  );
}