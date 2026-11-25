import React, { useEffect, useMemo, useState } from 'react';
import { ChevronRight, Play, RotateCcw, X } from 'lucide-react';
import { ROUTES } from '../data/routes';
import { useAppStore } from '../store/useAppStore';
import { Trek } from '../types/focustrail';
import { formatDistance, formatDurationCompact } from '../utils/geo';
import { FocusAnalyticsPanel } from './FocusAnalyticsPanel';
import { TrailMap } from './TrailMap';

export const ArchiveView: React.FC = () => {
  const {
    state,
    activeTrek,
    pausedTreks,
    completedTreks,
    openRouteDetail,
    selectOrResumeRoute,
    setActiveTab,
    updateSettings,
  } = useAppStore();

  const [subView, setSubView] = useState<'stats' | 'treks'>('stats');
  const [reportTrek, setReportTrek] = useState<Trek | null>(null);
  const [replayMeters, setReplayMeters] = useState<number>(0);
  const [isReplaying, setIsReplaying] = useState(false);

  const completedRoutes = useMemo(
    () =>
      completedTreks
        .map((t) => ROUTES.find((r) => r.id === t.routeId))
        .filter((r): r is NonNullable<typeof r> => Boolean(r)),
    [completedTreks]
  );

  const completedRouteIds = useMemo(
    () => completedRoutes.map((r) => r.id),
    [completedRoutes]
  );

  const countriesCount = useMemo(
    () => new Set(completedRoutes.map((r) => r.country)).size,
    [completedRoutes]
  );

  const rangesCount = useMemo(
    () => new Set(completedRoutes.map((r) => r.mountainRange)).size,
    [completedRoutes]
  );

  // Animated trail replay loop inside Trek Report Modal
  useEffect(() => {
    if (!isReplaying || !reportTrek) return;
    const route = ROUTES.find((r) => r.id === reportTrek.routeId);
    if (!route) return;
    const totalM = route.distanceKm * 1000;
    const step = totalM / 60;
    const timer = window.setInterval(() => {
      setReplayMeters((m) => {
        if (m + step >= totalM) {
          setIsReplaying(false);
          return totalM;
        }
        return m + step;
      });
    }, 60);
    return () => clearInterval(timer);
  }, [isReplaying, reportTrek]);

  const ongoingList = [
    ...(activeTrek ? [activeTrek] : []),
    ...pausedTreks,
  ];

  const reportRoute = reportTrek
    ? ROUTES.find((r) => r.id === reportTrek.routeId) ?? null
    : null;
  const reportSessions = reportTrek
    ? state.sessions.filter((s) => s.trekId === reportTrek.id)
    : [];

  return (
    <div className="min-h-[100dvh] pb-24 px-5 pt-6 space-y-6">
      {/* Header */}
      <header className="space-y-3">
        <div className="space-y-1">
          <h1 className="font-serif-editorial text-2xl font-semibold">足迹与统计</h1>
          <p className="text-xs text-[var(--ink-muted)]">
            每一步专注重走山河 · 专注洞察与档案永久留存
          </p>
        </div>

        {/* Subview Segmented Switcher */}
        <div className="grid grid-cols-2 gap-1 p-1 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]">
          <button
            type="button"
            onClick={() => setSubView('stats')}
            className={`min-h-[40px] rounded-xl text-xs font-medium transition-colors ${
              subView === 'stats'
                ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
            }`}
          >
            统计洞察
          </button>
          <button
            type="button"
            onClick={() => setSubView('treks')}
            className={`min-h-[40px] rounded-xl text-xs font-medium transition-colors ${
              subView === 'treks'
                ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
            }`}
          >
            旅程档案
          </button>
        </div>
      </header>

      {subView === 'stats' ? (
        <FocusAnalyticsPanel />
      ) : (
        <div className="space-y-7">
          {/* World Footprint Map */}
          <section className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden">
            <div className="h-48 w-full relative">
              <TrailMap
                mode="footprint"
                mapStyle={state.settings.mapStyle}
                theme={state.settings.theme}
                routes={ROUTES}
                completedRouteIds={completedRouteIds}
                onChangeMapStyle={(mapStyle) => updateSettings({ mapStyle })}
                controlsClassName="top-2.5 right-2.5"
              />
              <div className="pointer-events-none absolute inset-x-0 bottom-0 h-10 bg-gradient-to-t from-[var(--bg-surface)] to-transparent" />
            </div>
            <div className="px-4 py-3 flex items-center justify-between text-xs">
              <span className="font-medium text-[var(--ink-primary)]">世界足迹总览</span>
              <span className="font-mono-tabular text-[var(--ink-muted)]">
                {countriesCount} 个国家 · {rangesCount} 条山脉
              </span>
            </div>
          </section>

          {/* Ongoing & Paused Treks */}
          {ongoingList.length > 0 && (
            <section className="space-y-3">
              <div className="flex items-center justify-between">
                <h2 className="text-xs font-medium tracking-wider text-[var(--ink-muted)]">
                  进行中与搁置旅程 ({ongoingList.length})
                </h2>
              </div>

              <div className="space-y-2.5">
                {ongoingList.map((trek) => {
                  const route = ROUTES.find((r) => r.id === trek.routeId);
                  if (!route) return null;
                  const pct = Math.min(100, (trek.walkedMeters / (route.distanceKm * 1000)) * 100);
                  const isCurrent = trek.status === 'active';
                  return (
                    <div
                      key={trek.id}
                      onClick={() => openRouteDetail(route.id)}
                      role="button"
                      tabIndex={0}
                      onKeyDown={(e) => e.key === 'Enter' && openRouteDetail(route.id)}
                      className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 flex items-center justify-between gap-3 cursor-pointer active:scale-[0.99] transition-transform"
                    >
                      <div className="min-w-0 flex-1 space-y-1.5">
                        <div className="flex items-center gap-2 text-[11px] text-[var(--ink-muted)]">
                          <span>{isCurrent ? '当前进行中' : '已搁置'}</span>
                          <span>·</span>
                          <span className="font-mono-tabular">{pct.toFixed(1)}%</span>
                        </div>
                        <p className="font-serif-editorial text-base font-semibold truncate">
                          {route.name}
                        </p>
                        <p className="text-[11px] font-mono-tabular text-[var(--ink-muted)]">
                          {(trek.walkedMeters / 1000).toFixed(2)} / {route.distanceKm} km ·{' '}
                          {formatDurationCompact(trek.focusSecondsTotal)}
                        </p>
                      </div>
                      {!isCurrent ? (
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            selectOrResumeRoute(route.id);
                          }}
                          className="px-3 py-2 rounded-xl border border-[var(--hairline)] text-xs font-medium text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)] shrink-0"
                        >
                          切回此路
                        </button>
                      ) : (
                        <ChevronRight className="w-4 h-4 text-[var(--ink-muted)] shrink-0" />
                      )}
                    </div>
                  );
                })}
              </div>
            </section>
          )}

          {/* Completed Treks */}
          <section className="space-y-3">
            <h2 className="text-xs font-medium tracking-wider text-[var(--ink-muted)]">
              已完成旅程 ({completedTreks.length})
            </h2>

            {completedTreks.length === 0 ? (
              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-6 text-center space-y-3">
                <p className="text-sm text-[var(--ink-secondary)]">你还没有走过任何路线，去地图上选一条吧</p>
                <button
                  type="button"
                  onClick={() => setActiveTab('explore')}
                  className="px-4 py-2 rounded-full bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium"
                >
                  前往探索地图
                </button>
              </div>
            ) : (
              <div className="space-y-3">
                {completedTreks.map((trek) => {
                  const route = ROUTES.find((r) => r.id === trek.routeId);
                  if (!route) return null;
                  const dateStr = new Date(trek.finishedAt || trek.updatedAt).toLocaleDateString('zh-CN');
                  return (
                    <button
                      key={trek.id}
                      type="button"
                      onClick={() => {
                        setReportTrek(trek);
                        setReplayMeters(route.distanceKm * 1000);
                        setIsReplaying(false);
                      }}
                      className="w-full text-left rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden flex items-stretch active:scale-[0.99] transition-transform"
                    >
                      <img
                        src={route.coverImage}
                        alt={route.name}
                        referrerPolicy="no-referrer"
                        className="w-24 object-cover shrink-0 dark:invert"
                      />
                      <div className="flex-1 p-3.5 flex flex-col justify-between min-w-0">
                        <div>
                          <p className="text-[10px] font-mono-tabular text-[var(--ink-muted)]">
                            {dateStr} 抵达
                          </p>
                          <h3 className="font-serif-editorial text-base font-semibold truncate mt-0.5">
                            {route.name}
                          </h3>
                        </div>
                        <div className="flex items-center justify-between text-[11px] font-mono-tabular text-[var(--ink-secondary)] mt-2">
                          <span>
                            {route.distanceKm} km · {formatDurationCompact(trek.focusSecondsTotal)}
                          </span>
                          <span>分心 {trek.distractionCount} 次</span>
                        </div>
                      </div>
                    </button>
                  );
                })}
              </div>
            )}
          </section>
        </div>
      )}

      {/* Trek Detailed Report Modal with Replay */}
      {reportTrek && reportRoute && (
        <div
          className="fixed inset-0 z-50 bg-black/65 backdrop-blur-sm flex items-end justify-center"
          onClick={() => setReportTrek(null)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-[430px] max-h-[88dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
          >
            <div className="flex items-center justify-between px-5 py-4 border-b border-[var(--hairline)]">
              <div>
                <p className="text-[11px] text-[var(--ink-muted)]">旅程报告</p>
                <h3 className="font-serif-editorial text-lg font-semibold">{reportRoute.name}</h3>
              </div>
              <button
                type="button"
                onClick={() => setReportTrek(null)}
                aria-label="关闭报告"
                className="w-9 h-9 rounded-full border border-[var(--hairline)] flex items-center justify-center"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="overflow-y-auto p-5 space-y-5">
              {/* Replay Map */}
              <div className="rounded-2xl border border-[var(--hairline)] overflow-hidden">
                <div className="h-44 w-full">
                  <TrailMap
                    mode="replay"
                    mapStyle={state.settings.mapStyle}
                    theme={state.settings.theme}
                    route={reportRoute}
                    walkedMeters={replayMeters}
                    onChangeMapStyle={(mapStyle) => updateSettings({ mapStyle })}
                    controlsClassName="top-2.5 right-2.5"
                  />
                </div>
                <div className="px-3.5 py-2.5 bg-[var(--bg-surface)] flex items-center justify-between border-t border-[var(--hairline)]">
                  <span className="text-xs font-mono-tabular text-[var(--ink-secondary)]">
                    回放进度：{(replayMeters / 1000).toFixed(2)} / {reportRoute.distanceKm} km
                  </span>
                  <button
                    type="button"
                    onClick={() => {
                      setReplayMeters(0);
                      setIsReplaying(true);
                    }}
                    className="flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium"
                  >
                    {isReplaying ? <RotateCcw className="w-3 h-3" /> : <Play className="w-3 h-3" />}
                    <span>{isReplaying ? '重播中' : '回放轨迹'}</span>
                  </button>
                </div>
              </div>

              {/* Metrics */}
              <div className="grid grid-cols-3 gap-2.5 text-center">
                <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-3">
                  <p className="text-[11px] text-[var(--ink-muted)]">总投入</p>
                  <p className="font-mono-tabular text-sm font-semibold mt-1">
                    {formatDurationCompact(reportTrek.focusSecondsTotal)}
                  </p>
                </div>
                <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-3">
                  <p className="text-[11px] text-[var(--ink-muted)]">分心次数</p>
                  <p className="font-mono-tabular text-sm font-semibold mt-1">
                    {reportTrek.distractionCount} 次
                  </p>
                </div>
                <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-3">
                  <p className="text-[11px] text-[var(--ink-muted)]">放弃断点</p>
                  <p className="font-mono-tabular text-sm font-semibold mt-1">
                    {reportTrek.abandonCount} 次
                  </p>
                </div>
              </div>

              {/* Segment Breakdown */}
              <div className="space-y-2.5">
                <h4 className="text-xs font-medium text-[var(--ink-muted)]">专注分段记录</h4>
                {reportSessions.length === 0 ? (
                  <p className="text-xs text-[var(--ink-muted)]">暂无分段明细</p>
                ) : (
                  <div className="divide-y divide-[var(--hairline)] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-4">
                    {reportSessions.map((s) => {
                      const tagName =
                        state.focusTags.find((t) => t.id === s.tagId)?.name ?? '静心探索';
                      return (
                        <div key={s.id} className="py-3 flex items-center justify-between text-xs">
                          <div>
                            <p className="font-medium text-[var(--ink-primary)]">
                              {new Date(s.endedAt).toLocaleDateString('zh-CN')} · {tagName}
                            </p>
                            <p className="text-[11px] text-[var(--ink-muted)]">
                              有效 {Math.round(s.effectiveSeconds / 60)} 分钟 · 分心 {s.distractCount} 次
                            </p>
                          </div>
                          <span className="font-mono-tabular font-semibold">
                            +{formatDistance(s.metersEarned)}
                          </span>
                        </div>
                      );
                    })}
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
