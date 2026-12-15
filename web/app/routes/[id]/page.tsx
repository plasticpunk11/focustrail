import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import RouteInteractive from '@/components/RouteInteractive';
import MarketingShell from '@/components/MarketingShell';
import { buildCumulativeTrack, trackPositionAt } from '@/lib/geo';
import { Ico } from '@/lib/icons';
import {
  allRouteIds,
  creditFor,
  landmarksFor,
  routeById,
} from '@/lib/catalog';
import {
  coverSrc,
  difficultyLabel,
  focusSecondsForKm,
  formatDurationCompact,
  formatKm,
} from '@/lib/format';
import { ogCardUrl, OG_CARD_SIZE } from '@/lib/og';

const SITE = 'https://focustrail-web.pages.dev';

type Params = { id: string };

export function generateStaticParams(): Params[] {
  return allRouteIds().map((id) => ({ id }));
}

export async function generateMetadata({
  params,
}: {
  params: Promise<Params>;
}): Promise<Metadata> {
  const { id } = await params;
  const route = routeById(id);
  if (!route) return { title: '路线未找到' };
  const title = `${route.name} · ${route.distanceKm} km 真实轨迹`;
  const description = `${route.region}，全程 ${route.distanceKm} km、爬升 ${route.elevationGainM ?? 0} m。${route.intro}`;
  const og = ogCardUrl(route.id);
  return {
    title,
    description,
    alternates: { canonical: `/routes/${route.id}/` },
    openGraph: {
      title,
      description,
      type: 'article',
      images: og
        ? [{ url: og, ...OG_CARD_SIZE }]
        : [{ url: coverSrc(route.id, 960), width: 960, height: 1200 }],
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: [og ?? coverSrc(route.id, 960)],
    },
  };
}

export default async function RouteDetailPage({
  params,
}: {
  params: Promise<Params>;
}) {
  const { id } = await params;
  const route = routeById(id);
  if (!route) notFound();

  const landmarks = landmarksFor(route.id);
  const credit = creditFor(route.id);
  const focusSeconds = focusSecondsForKm(route.distanceKm);
  const track = buildCumulativeTrack(route.coordinates, route.distanceKm);
  const detailMilestones = route.milestones.map((m) => {
    const pos = trackPositionAt(track, Math.min(m.km * 1000, track.total));
    return {
      name: m.name,
      km: m.km,
      note: m.note,
      isFinish: m.isFinish,
      lat: pos.lat,
      lng: pos.lng,
    };
  });
  const jsonLd = {
    '@context': 'https://schema.org',
    '@type': 'TouristAttraction',
    name: route.name,
    alternateName: route.englishName,
    description: route.intro,
    image: `${SITE}${coverSrc(route.id, 960)}`,
    url: `${SITE}/routes/${route.id}/`,
    touristType: route.themes,
    address: {
      '@type': 'PostalAddress',
      addressRegion: route.region,
      addressCountry: route.country,
    },
  };

  return (
    <MarketingShell staticHeader openHref={`/app/routes/${route.id}/`}>
    <main className="detail">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
      />
      <div className="detail-inner">
        <header className="detail-hero">
          <img
            src={coverSrc(route.id, 960)}
            srcSet={`${coverSrc(route.id, 480)} 480w, ${coverSrc(route.id, 960)} 960w`}
            sizes="(min-width: 700px) 640px, 100vw"
            alt={`${route.name}沿途实景`}
            fetchPriority="high"
            width={960}
            height={1200}
          />
          <a className="iconbtn back" href="/" aria-label="返回官网">
            <Ico name="back" size={17} />
          </a>
          <div className="htxt">
            <div className="rg">
              {route.region}
              {route.themes?.length ? ` · ${route.themes.join(' · ')}` : ''}
            </div>
            <h1>{route.name}</h1>
            <div className="en">{route.englishName}</div>
          </div>
        </header>

        <div className="metrics">
          <div className="metric">
            <b>{formatDurationCompact(focusSeconds)}</b>
            <span>全程累计专注</span>
          </div>
          <div className="metric">
            <b>{formatKm(route.distanceKm)} km</b>
            <span>真实长度</span>
          </div>
          <div className="metric">
            <div className="stars" aria-label={`难度 ${route.difficulty} / 5`}>
              {[1, 2, 3, 4, 5].map((n) => (
                <Ico
                  key={n}
                  name="star"
                  size={12}
                  className={n <= route.difficulty ? '' : 'off'}
                  strokeWidth={n <= route.difficulty ? 1.6 : 1.2}
                />
              ))}
            </div>
            <span>难度 · {difficultyLabel(route.difficulty)}</span>
          </div>
        </div>

        <div className="detail-body">
          <div className="detail-note">
            <Ico name="sliders" size={11} />
            每专注 1 分钟前进 100 米 · 可分多次完成，进度自动保存
          </div>
          <p className="detail-intro">{route.intro}</p>
          {route.bestSeason && <p className="detail-season">最佳季节：{route.bestSeason}</p>}

          <RouteInteractive
            routeId={route.id}
            landmarks={landmarks}
            milestones={detailMilestones}
          />

          <div className="disclaimer">
            <Ico name="info" size={14} />
            <span>行前提示：{route.disclaimer ?? '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。'}</span>
          </div>

          {credit && (
            <p className="credit">
              封面照片：
              {credit.sourceUrl ? (
                <a href={credit.sourceUrl} target="_blank" rel="noreferrer">
                  {credit.author}
                </a>
              ) : (
                credit.author
              )}{' '}
              · {credit.license} · {credit.source}
            </p>
          )}
        </div>

        <div className="detail-cta">
          <a className="btn btn-primary" href={`/app/routes/${route.id}/`}>
            在 Web 版打开
            <Ico name="arrowRight" size={16} />
          </a>
        </div>
      </div>
    </main>
    </MarketingShell>
  );
}