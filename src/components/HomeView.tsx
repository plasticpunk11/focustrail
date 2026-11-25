import React from 'react';
import { ArrowUpRight, Compass, Settings, Sparkles } from 'lucide-react';
import { ROUTES } from '../data/routes';
import { useAppStore } from '../store/useAppStore';
import { formatDistance } from '../utils/geo';

export const HomeView: React.FC = () => {
  const {
    state,
    activeTrek,
    activeRoute,
    todayMinutes,
    setActiveTab,
    openRouteDetail,
    openDepartureConfig,
    selectOrResumeRoute,
    setShowSettings,
    resumeSavedFocusSnapshot,
    clearFocusSnapshot,
  } = useAppStore();

  const dailyGoal = state.settings.dailyGoalMinutes || 60;
  const ringProgress = Math.min(1, todayMinutes / dailyGoal);
  const ringRadius = 36;
  const ringCirc = 2 * Math.PI * ringRadius;
  const ringOffset = ringCirc * (1 - ringProgress);

  const todayFormatted = new Intl.DateTimeFormat('zh-CN', {
    month: 'long',
    day: 'numeric',
    weekday: 'short',
  }).format(new Date());

  // Compute next milestone for active trek
  const nextMilestone = React.useMemo(() => {
    if (!activeRoute || !activeTrek) return null;
    const walkedKm = activeTrek.walkedMeters / 1000;
    return activeRoute.milestones.find((m) => m.km > walkedKm + 0.01) ?? null;
  }, [activeRoute, activeTrek]);

  const progressPct =
    activeRoute && activeTrek
      ? Math.min(100, (activeTrek.walkedMeters / (activeRoute.distanceKm * 1000)) * 100)
      : 0;

  const starterRoutes = ROUTES.filter((r) => r.priceType === 'free').slice(0, 3);
  const pendingSnap = state.activeFocusSnapshot;
  const snapRoute = pendingSnap ? ROUTES.find((r) => r.id === pendingSnap.routeId) : null;

  return (
    <div className="min-h-[100dvh] pb-24 px-5 pt-5 flex flex-col justify-between gap-6">
      {/* Top Bar */}
      <header className="flex items-center justify-between">
        <span className="font-serif-editorial text-xl font-semibold tracking-tight text-[var(--ink-primary)]">
          FocusTrail.
        </span>
        <button
          type="button"
          onClick={() => setShowSettings(true)}
          aria-label="打开设置"
          className="w-11 h-11 rounded-full border border-[var(--hairline)] bg-[var(--bg-surface)] flex items-center justify-center text-[var(--ink-primary)] hover:bg-[var(--bg-elevated)] active:scale-95 transition-all"
        >
          <Settings className="w-[18px] h-[18px]" />
        </button>
      </header>

      {/* Editorial Intro matching mono. */}
      <section className="space-y-1.5">
        <h1 className="font-serif-editorial text-[28px] leading-[1.22] font-semibold tracking-tight text-[var(--ink-primary)]">
          少一点喧嚣，
          <br />
          多一步山野。
        </h1>
        <p className="text-xs text-[var(--ink-muted)] tracking-wide">
          {todayFormatted} · 以专注丈量世界
        </p>
      </section>

      {pendingSnap && snapRoute && (
        <section className="rounded-2xl border border-[var(--ink-primary)]/35 bg-[var(--bg-surface)] p-4 flex items-center justify-between gap-3">
          <div className="min-w-0">
            <p className="text-xs font-semibold truncate">
              检测到未结算专注：{snapRoute.name}
            </p>
            <p className="text-[11px] font-mono-tabular text-[var(--ink-muted)] mt-0.5">
              已记录 {Math.max(1, Math.round(pendingSnap.effectiveSeconds / 60))} 分钟
            </p>
          </div>
          <div className="flex items-center gap-1.5 shrink-0">
            <button
              type="button"
              onClick={clearFocusSnapshot}
              className="px-2.5 py-1.5 rounded-xl border border-[var(--hairline)] text-[11px] text-[var(--ink-muted)]"
            >
              丢弃
            </button>
            <button
              type="button"
              onClick={resumeSavedFocusSnapshot}
              className="px-3 py-1.5 rounded-xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-[11px] font-medium"
            >
              恢复计时
            </button>
          </div>
        </section>
      )}

      {/* 1. Current Journey Card */}
      <section aria-label="当前旅程">
        {activeTrek && activeRoute ? (
          <div
            onClick={() => openRouteDetail(activeRoute.id)}
            role="button"
            tabIndex={0}
            onKeyDown={(e) => e.key === 'Enter' && openRouteDetail(activeRoute.id)}
            className="group relative rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] overflow-hidden cursor-pointer active:scale-[0.99] transition-transform"
          >
            {/* Cover Artwork */}
            <div className="relative h-44 w-full overflow-hidden bg-[var(--bg-elevated)]">
              <img
                src={activeRoute.coverImage}
                alt={activeRoute.name}
                referrerPolicy="no-referrer"
                className="w-full h-full object-cover scale-[1.2] dark:invert dark:opacity-85 transition-transform duration-500 group-hover:scale-[1.24]"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-[var(--bg-surface)] via-[var(--bg-surface)]/30 to-transparent" />
              <div className="absolute top-3.5 left-4 right-4 flex items-center justify-between text-[11px] text-[var(--ink-primary)]/80">
                <span className="font-medium tracking-wide">正在行进</span>
                <span className="font-mono-tabular">
                  {activeRoute.region}
                </span>
              </div>
            </div>

            {/* Card Body */}
            <div className="px-5 pb-5 -mt-4 relative z-10 space-y-3.5">
              <div className="flex items-end justify-between gap-3">
                <div>
                  <h2 className="font-serif-editorial text-xl font-semibold text-[var(--ink-primary)]">
                    {activeRoute.name}
                  </h2>
                  <p className="text-xs text-[var(--ink-muted)] mt-0.5">
                    {nextMilestone
                      ? `距「${nextMilestone.name}」还差 ${formatDistance(
                          Math.max(0, nextMilestone.km * 1000 - activeTrek.walkedMeters)
                        )}`
                      : '即将抵达终点'}
                  </p>
                </div>
                <span className="font-mono-tabular text-lg font-semibold text-[var(--ink-primary)] shrink-0">
                  {progressPct.toFixed(1)}%
                </span>
              </div>

              {/* Clean Minimal Progress Bar */}
              <div className="space-y-1.5">
                <div className="w-full h-1.5 rounded-full bg-[var(--bg-elevated)] overflow-hidden">
                  <div
                    className="h-full rounded-full bg-[var(--ink-primary)] transition-all duration-500"
                    style={{ width: `${progressPct}%` }}
                  />
                </div>
                <div className="flex items-center justify-between text-[11px] font-mono-tabular text-[var(--ink-muted)]">
                  <span>已走 {(activeTrek.walkedMeters / 1000).toFixed(2)} km</span>
                  <span>全程 {activeRoute.distanceKm.toFixed(1)} km</span>
                </div>
              </div>
            </div>
          </div>
        ) : (
          <div className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-4">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-2xl border border-[var(--hairline)] flex items-center justify-center">
                <Compass className="w-5 h-5 text-[var(--ink-primary)]" />
              </div>
              <div>
                <h2 className="font-serif-editorial text-lg font-semibold">开始一段旅程</h2>
                <p className="text-xs text-[var(--ink-muted)]">挑选一条入门路线，马上出发</p>
              </div>
            </div>
            <div className="divide-y divide-[var(--hairline)]">
              {starterRoutes.map((r) => (
                <button
                  key={r.id}
                  type="button"
                  onClick={() => {
                    selectOrResumeRoute(r.id);
                    openRouteDetail(r.id);
                  }}
                  className="w-full py-3 flex items-center justify-between text-left hover:opacity-80 transition-opacity min-h-[44px]"
                >
                  <div>
                    <p className="text-sm font-medium text-[var(--ink-primary)]">{r.name}</p>
                    <p className="text-[11px] text-[var(--ink-muted)]">
                      {r.region} · {r.distanceKm} km
                    </p>
                  </div>
                  <ArrowUpRight className="w-4 h-4 text-[var(--ink-muted)]" />
                </button>
              ))}
            </div>
          </div>
        )}
      </section>

      {/* 2. Quick Start (Strictly 2 buttons per PRD 4.2) */}
      <section aria-label="快速开始" className="grid grid-cols-5 gap-2.5">
        <button
          type="button"
          onClick={() => {
            if (activeRoute) {
              openDepartureConfig(activeRoute.id);
            } else {
              setActiveTab('explore');
            }
          }}
          className="col-span-3 h-12 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] font-medium text-sm flex items-center justify-center gap-2 shadow-sm active:scale-[0.98] transition-transform"
        >
          <span>{activeRoute ? '继续徒步' : '挑选路线'}</span>
          <ArrowUpRight className="w-4 h-4" />
        </button>

        <button
          type="button"
          onClick={() => setActiveTab('explore')}
          className="col-span-2 h-12 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-primary)] font-medium text-sm flex items-center justify-center hover:bg-[var(--bg-elevated)] active:scale-[0.98] transition-all"
        >
          换一条路线
        </button>
      </section>

      {/* 3. Today Focus Ring */}
      <section
        aria-label="今日专注"
        className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 flex items-center justify-between gap-4"
      >
        <div className="space-y-1.5">
          <p className="text-[11px] tracking-[0.12em] text-[var(--ink-muted)]">TODAY’S FOCUS</p>
          <p className="font-mono-tabular text-2xl font-semibold text-[var(--ink-primary)]">
            {todayMinutes} <span className="text-xs font-normal text-[var(--ink-muted)]">/ {dailyGoal} 分钟</span>
          </p>
          <div className="flex items-center gap-1.5 text-xs text-[var(--ink-secondary)]">
            <Sparkles className="w-3.5 h-3.5 text-[var(--ink-muted)]" />
            <span>1 分钟 = {state.settings.convertRate} 米行进</span>
          </div>
        </div>

        {/* Circular Progress Ring with Streak inside */}
        <div className="relative w-[88px] h-[88px] shrink-0 flex items-center justify-center">
          <svg className="w-full h-full -rotate-90" viewBox="0 0 88 88">
            <circle
              cx="44"
              cy="44"
              r={ringRadius}
              fill="none"
              stroke="var(--bg-elevated)"
              strokeWidth="5"
            />
            <circle
              cx="44"
              cy="44"
              r={ringRadius}
              fill="none"
              stroke="var(--ink-primary)"
              strokeWidth="5"
              strokeLinecap="round"
              strokeDasharray={ringCirc}
              strokeDashoffset={ringOffset}
              className="transition-all duration-700"
            />
          </svg>
          <div className="absolute inset-0 flex flex-col items-center justify-center text-center">
            <span className="font-mono-tabular text-base font-semibold leading-none text-[var(--ink-primary)]">
              {state.streakDays}
            </span>
            <span className="text-[10px] text-[var(--ink-muted)] mt-1">连续天</span>
          </div>
        </div>
      </section>
    </div>
  );
};
