import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import AppShell from '@/components/AppShell';
import RouteInteractive from '@/components/RouteInteractive';
import StartButton from '@/components/StartButton';
import { buildCumulativeTrack, trackPositionAt } from '@/lib/geo';
import { Ico } from '@/lib/icons';
import { allRouteIds, creditFor, landmarksFor, routeById } from '@/lib/catalog';
import {
  coverSrc,
  difficultyLabel,
  focusSecondsForKm,
  formatDurationCompact,
  formatKm,
} from '@/lib/format';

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
  return { title: route.name, robots: { index: false, follow: false } };
}

export default async function AppRoutePage({ params }: { params: Promise<Params> }) {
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

  return (
    <AppShell title={route.name}>
      <div className="app-route">
        <div className="app-cover">
          <img
            src={coverSrc(route.id, 960)}
            srcSet={`${coverSrc(route.id, 480)} 480w, ${coverSrc(route.id, 960)} 960w`}
            sizes="100vw"
            alt={`${route.name}沿途实景`}
            fetchPriority="high"
            width={960}
            height={1200}
          />
          <div className="app-cover-txt">
            <div className="rg">{route.region}</div>
            <h1>{route.name}</h1>
            <div className="en">{route.englishName}</div>
          </div>
        </div>

        <div className="app-metrics">
          <div>
            <b>{formatDurationCompact(focusSeconds)}</b>
            <span>累计专注</span>
          </div>
          <div>
            <b>{formatKm(route.distanceKm)} km</b>
            <span>真实长度</span>
          </div>
          <div>
            <b>{difficultyLabel(route.difficulty)}</b>
            <span>难度 {route.difficulty}/5</span>
          </div>
        </div>

        <div className="app-route-body">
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
      </div>

      <div className="app-cta-bar">
        <StartButton />
      </div>
    </AppShell>
  );
}