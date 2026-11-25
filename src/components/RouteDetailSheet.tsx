import React, { useMemo, useState } from 'react';
import { ArrowLeft, Check, Lock, MapPin } from 'lucide-react';
import { ROUTES } from '../data/routes';
import { useAppStore } from '../store/useAppStore';
import { formatDistance, formatDurationCompact } from '../utils/geo';
import { buildCumulativeTrack, getPositionAtMeters } from '../utils/geo';
import { ElevationProfile } from './ElevationProfile';
import { TrailMap } from './TrailMap';

export const RouteDetailSheet: React.FC = () => {
  const {
    state,
    detailRouteId,
    openRouteDetail,
    openDepartureConfig,
    isRouteUnlocked,
    selectOrResumeRoute,
    restartCompletedRoute,
    setShowStore,
    updateSettings,
  } = useAppStore();

  const [focusTarget, setFocusTarget] = useState<{
    lat: number;
    lng: number;
    zoom?: number;
  } | null>(null);
  const [limitNotice, setLimitNotice] = useState<string | null>(null);

  const route = useMemo(
    () => ROUTES.find((r) => r.id === detailRouteId) ?? null,
    [detailRouteId]
  );

  if (!route) return null;

  const unlocked = isRouteUnlocked(route);
  const existingTrek =
    state.treks.find((t) => t.routeId === route.id && t.status !== 'finished') ??
    state.treks.find((t) => t.routeId === route.id && t.status === 'finished') ??
    null;

  const isCompleted = existingTrek?.status === 'finished';
  const walkedMeters = existingTrek ? existingTrek.walkedMeters : 0;
  const progressPct = Math.min(100, (walkedMeters / (route.distanceKm * 1000)) * 100);
  const track = buildCumulativeTrack(route.coordinates, route.distanceKm);

  const handleStart = () => {
    if (!unlocked) {
      setShowStore(true);
      return;
    }
    if (isCompleted) {
      restartCompletedRoute(route.id);
      openDepartureConfig(route.id);
      return;
    }
    const res = selectOrResumeRoute(route.id);
    if (!res.ok && res.reason) {
      setLimitNotice(res.reason);
      return;
    }
    openDepartureConfig(route.id);
  };

  return (
    <div className="fixed inset-0 z-50 flex justify-center bg-[var(--bg-canvas)]">
      <div className="relative w-full max-w-[430px] h-[100dvh] flex flex-col bg-[var(--bg-canvas)] overflow-hidden">
        {/* Top Bar */}
        <header className="shrink-0 h-14 px-4 flex items-center justify-between border-b border-[var(--hairline)] bg-[var(--bg-canvas)]/90 backdrop-blur-md z-20">
          <button
            type="button"
            onClick={() => openRouteDetail(null)}
            aria-label="返回"
            className="w-10 h-10 -ml-1 rounded-full flex items-center justify-center hover:bg-[var(--bg-elevated)] active:scale-95 transition-all"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <span className="text-sm font-medium truncate max-w-[200px]">路线详情</span>
          <div className="w-10" />
        </header>

        {/* Scrollable Content */}
        <div className="flex-1 overflow-y-auto pb-28">
          {/* Cover + Card Header */}
          <div className="relative h-48 w-full overflow-hidden bg-[var(--bg-elevated)]">
            <img
              src={route.coverImage}
              alt={route.name}
              referrerPolicy="no-referrer"
              className="w-full h-full object-cover scale-[1.2] dark:invert dark:opacity-85"
            />
            <div className="absolute inset-0 bg-gradient-to-t from-[var(--bg-canvas)] via-[var(--bg-canvas)]/35 to-transparent" />
            <div className="absolute bottom-4 left-5 right-5">
              <p className="text-[11px] text-[var(--ink-secondary)]">
                {route.region} · {route.themes.join(' · ')}
              </p>
              <h1 className="font-serif-editorial text-2xl font-semibold text-[var(--ink-primary)] mt-1">
                {route.name}
              </h1>
              <p className="text-xs text-[var(--ink-muted)] mt-0.5">{route.englishName}</p>
            </div>
          </div>

          <div className="px-5 pt-4 space-y-6">
            {/* Key Specs Row */}
            <div className="grid grid-cols-4 gap-2 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] py-3 px-2 text-center">
              <div>
                <p className="font-mono-tabular text-sm font-semibold">{route.distanceKm} km</p>
                <p className="text-[10px] text-[var(--ink-muted)] mt-0.5">总里程</p>
              </div>
              <div>
                <p className="font-mono-tabular text-sm font-semibold">+{route.elevationGainM}m</p>
                <p className="text-[10px] text-[var(--ink-muted)] mt-0.5">累计爬升</p>
              </div>
              <div>
                <p className="font-mono-tabular text-sm font-semibold">{route.daysSuggested} 天</p>
                <p className="text-[10px] text-[var(--ink-muted)] mt-0.5">建议行程</p>
              </div>
              <div>
                <p className="font-mono-tabular text-sm font-semibold">
                  {'★'.repeat(route.difficulty)}
                </p>
                <p className="text-[10px] text-[var(--ink-muted)] mt-0.5">难度</p>
              </div>
            </div>

            {/* Real Map Preview */}
            <div className="space-y-2">
              <div className="flex items-center justify-between text-xs">
                <span className="font-medium">真实轨迹预览</span>
                <span className="text-[11px] text-[var(--ink-muted)]">点击下方里程碑定位</span>
              </div>
              <div className="relative h-48 w-full rounded-2xl border border-[var(--hairline)] overflow-hidden">
                <TrailMap
                  mode="preview"
                  mapStyle={state.settings.mapStyle}
                  theme={state.settings.theme}
                  route={route}
                  walkedMeters={walkedMeters}
                  focusTargetLatLng={focusTarget}
                  onChangeMapStyle={(mapStyle) => updateSettings({ mapStyle })}
                  controlsClassName="top-2.5 right-2.5"
                />
                {!unlocked && (
                  <div className="absolute bottom-2.5 left-2.5 right-2.5 rounded-xl bg-black/75 backdrop-blur-md px-3 py-2 flex items-center justify-between text-[11px] text-white">
                    <span className="flex items-center gap-1.5">
                      <Lock className="w-3.5 h-3.5" />
                      <span>未解锁路线仅展示起点预览</span>
                    </span>
                    <button
                      type="button"
                      onClick={() => setShowStore(true)}
                      className="underline font-medium"
                    >
                      去解锁
                    </button>
                  </div>
                )}
              </div>
            </div>

            {/* Elevation Profile */}
            <ElevationProfile route={route} walkedMeters={walkedMeters} />

            {/* User Progress Summary */}
            {existingTrek && (
              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-2">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium">我的进度</span>
                  <span className="font-mono-tabular font-semibold">
                    {formatDistance(walkedMeters)} ({progressPct.toFixed(1)}%)
                  </span>
                </div>
                <p className="text-[11px] text-[var(--ink-muted)] font-mono-tabular">
                  累计专注 {formatDurationCompact(existingTrek.focusSecondsTotal)} · 分心{' '}
                  {existingTrek.distractionCount} 次 · 放弃 {existingTrek.abandonCount} 次
                </p>
              </div>
            )}

            {/* Vertical Milestones Timeline */}
            <div className="space-y-3">
              <h2 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">
                沿途里程碑 ({route.milestones.length})
              </h2>
              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-4">
                {route.milestones.map((m, idx) => {
                  const reached = walkedMeters >= m.km * 1000 - 1;
                  const pos = getPositionAtMeters(track, m.km * 1000);
                  return (
                    <button
                      key={idx}
                      type="button"
                      onClick={() => setFocusTarget({ lat: pos.lat, lng: pos.lng, zoom: 13 })}
                      className="w-full flex items-start gap-3 text-left group"
                    >
                      <div
                        className={`mt-0.5 w-5 h-5 rounded-full border flex items-center justify-center shrink-0 transition-colors ${
                          reached
                            ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                            : 'border-[var(--hairline)] text-[var(--ink-muted)]'
                        }`}
                      >
                        {reached ? <Check className="w-3 h-3" /> : <MapPin className="w-2.5 h-2.5" />}
                      </div>
                      <div className="flex-1 min-w-0">
                        <div className="flex items-center justify-between gap-2">
                          <span className="text-sm font-medium group-hover:underline">
                            {m.name}
                          </span>
                          <span className="text-[11px] font-mono-tabular text-[var(--ink-muted)]">
                            {m.km.toFixed(1)} km
                          </span>
                        </div>
                        <p className="text-xs text-[var(--ink-muted)] mt-0.5 leading-relaxed">
                          {m.note}
                        </p>
                      </div>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Intro & Disclaimer */}
            <div className="space-y-3 text-xs leading-relaxed text-[var(--ink-secondary)]">
              <h2 className="font-medium text-[var(--ink-primary)]">路线简介与贴士</h2>
              <p>{route.intro}</p>
              <p className="text-[var(--ink-muted)]">最佳季节：{route.bestSeason}</p>
              <p className="text-[11px] text-[var(--ink-muted)] pt-2 border-t border-[var(--hairline)]">
                免责声明：{route.disclaimer}
              </p>
            </div>
          </div>
        </div>

        {/* Sticky Bottom CTA */}
        <div
          className="absolute bottom-0 left-0 right-0 p-4 pt-6 bg-gradient-to-t from-[var(--bg-canvas)] via-[var(--bg-canvas)] to-transparent z-20"
          style={{ paddingBottom: 'max(16px, env(safe-area-inset-bottom))' }}
        >
          {limitNotice && (
            <div className="mb-2.5 px-3 py-2 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-[11px] text-[var(--ink-primary)] flex items-center justify-between gap-2">
              <span>{limitNotice}</span>
              <button
                type="button"
                onClick={() => setShowStore(true)}
                className="underline font-medium shrink-0"
              >
                升级 Pro
              </button>
            </div>
          )}

          <button
            type="button"
            onClick={handleStart}
            className="w-full h-12 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] font-medium text-sm flex items-center justify-center gap-2 shadow-lg active:scale-[0.98] transition-transform"
          >
            {!unlocked ? (
              <>
                <Lock className="w-4 h-4" />
                <span>
                  {route.priceType === 'pro'
                    ? 'Pro 会员免费解锁'
                    : `解锁此路线 ¥${route.priceYuan}`}
                </span>
              </>
            ) : isCompleted ? (
              <span>再次徒步（重走此路）</span>
            ) : walkedMeters > 0 ? (
              <span>从断点继续出发</span>
            ) : (
              <span>从这里出发</span>
            )}
          </button>
        </div>
      </div>
    </div>
  );
};
