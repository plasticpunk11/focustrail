import React, { useMemo, useState } from 'react';
import {
  ChevronDown,
  ChevronUp,
  Lock,
  Search,
  SlidersHorizontal,
  X,
} from 'lucide-react';
import { ROUTES } from '../data/routes';
import { MAP_REGION_PRESETS } from '../data/trailLandmarks';
import { useAppStore } from '../store/useAppStore';
import { TrailMap } from './TrailMap';
import { ExploreGlobe, hasGlobeSupport } from './ExploreGlobe';

export const ExploreMapView: React.FC = () => {
  const {
    state,
    completedTreks,
    isRouteUnlocked,
    openRouteDetail,
    updateSettings,
  } = useAppStore();

  const [searchQuery, setSearchQuery] = useState('');
  const [showFilterSheet, setShowFilterSheet] = useState(false);
  const [regionFilter, setRegionFilter] = useState<'all' | 'china' | 'intl'>('all');
  const [diffFilter, setDiffFilter] = useState<'all' | 'easy' | 'mid' | 'hard'>('all');
  const [priceFilter, setPriceFilter] = useState<'all' | 'free' | 'paid'>('all');

  const [selectedRouteId, setSelectedRouteId] = useState<string | null>(null);
  const [visibleRouteIds, setVisibleRouteIds] = useState<string[]>(ROUTES.map((r) => r.id));
  const [carouselCollapsed, setCarouselCollapsed] = useState(false);
  const [activeRegionId, setActiveRegionId] = useState<string>('global');
  const [focusBounds, setFocusBounds] = useState<{
    bounds: [[number, number], [number, number]];
    maxZoom?: number;
    ts: number;
  } | null>(null);

  // 有 WebGL 时用 MapLibre 原生球体；否则回退 Leaflet 平面地图
  const useGlobe = useMemo(() => hasGlobeSupport(), []);

  const completedRouteIds = useMemo(
    () => completedTreks.map((t) => t.routeId),
    [completedTreks]
  );

  const filteredRoutes = useMemo(() => {
    return ROUTES.filter((r) => {
      const q = searchQuery.trim().toLowerCase();
      if (q) {
        const hay = `${r.name} ${r.englishName} ${r.region} ${r.themes.join(' ')}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      if (regionFilter === 'china' && r.country !== '中国') return false;
      if (regionFilter === 'intl' && r.country === '中国') return false;
      if (diffFilter === 'easy' && r.difficulty > 2) return false;
      if (diffFilter === 'mid' && r.difficulty !== 3) return false;
      if (diffFilter === 'hard' && r.difficulty < 4) return false;
      if (priceFilter === 'free' && r.priceType !== 'free') return false;
      if (priceFilter === 'paid' && r.priceType === 'free') return false;
      return true;
    });
  }, [searchQuery, regionFilter, diffFilter, priceFilter]);

  const selectedRoute = useMemo(
    () => ROUTES.find((r) => r.id === selectedRouteId) ?? null,
    [selectedRouteId]
  );

  const visibleFilteredRoutes = useMemo(() => {
    const inView = filteredRoutes.filter((r) => visibleRouteIds.includes(r.id));
    return inView.length > 0 ? inView : filteredRoutes;
  }, [filteredRoutes, visibleRouteIds]);

  const focusTarget = useMemo(() => {
    if (!selectedRoute) return null;
    const mid = selectedRoute.coordinates[Math.floor(selectedRoute.coordinates.length / 2)];
    return { lat: mid.lat, lng: mid.lng, zoom: 11 };
  }, [selectedRoute]);

  const activeFilterCount =
    (regionFilter !== 'all' ? 1 : 0) +
    (diffFilter !== 'all' ? 1 : 0) +
    (priceFilter !== 'all' ? 1 : 0);

  return (
    <div className="relative w-full h-[100dvh] overflow-hidden bg-[var(--bg-canvas)]">
      {/* 100% Fullscreen Interactive Real-World Map：优先用 MapLibre 原生球体 */}
      {useGlobe ? (
        <ExploreGlobe
          mapStyle={state.settings.mapStyle}
          theme={state.settings.theme}
          routes={filteredRoutes}
          completedRouteIds={completedRouteIds}
          selectedRouteId={selectedRouteId}
          focusTargetLatLng={focusTarget}
          focusBounds={focusBounds}
          onSelectRoute={(id) => {
            setSelectedRouteId(id);
          }}
          onVisibleRoutesChange={setVisibleRouteIds}
          onChangeMapStyle={(mapStyle) => updateSettings({ mapStyle })}
          showZoomControls={true}
          onResetGlobal={() => {
            setSelectedRouteId(null);
            setActiveRegionId('global');
          }}
          controlsClassName={selectedRoute ? 'top-[176px] right-4' : 'top-[116px] right-4'}
        />
      ) : (
        <TrailMap
          mode="explore"
          mapStyle={state.settings.mapStyle}
          theme={state.settings.theme}
          routes={filteredRoutes}
          completedRouteIds={completedRouteIds}
          selectedRouteId={selectedRouteId}
          focusTargetLatLng={focusTarget}
          focusBounds={focusBounds}
          onSelectRoute={(id) => {
            setSelectedRouteId(id);
          }}
          onVisibleRoutesChange={setVisibleRouteIds}
          onChangeMapStyle={(mapStyle) => updateSettings({ mapStyle })}
          showZoomControls={true}
          onResetGlobal={() => {
            setSelectedRouteId(null);
            setActiveRegionId('global');
          }}
          controlsClassName={selectedRoute ? 'top-[176px] right-4' : 'top-[116px] right-4'}
        />
      )}

      {/* Floating Top Capsule: Search + Filter */}
      <div className="absolute top-4 left-4 right-4 z-20 flex items-center gap-2">
        <div className="flex-1 h-11 rounded-full border border-[var(--hairline)] bg-[var(--bg-surface)]/85 backdrop-blur-xl px-3.5 flex items-center gap-2 shadow-lg">
          <Search className="w-4 h-4 text-[var(--ink-muted)] shrink-0" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="搜索路线、山脉或地区..."
            className="w-full bg-transparent text-xs text-[var(--ink-primary)] placeholder:text-[var(--ink-muted)] focus:outline-none"
          />
          {searchQuery && (
            <button
              type="button"
              onClick={() => setSearchQuery('')}
              aria-label="清除搜索"
              className="p-1 text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
            >
              <X className="w-3.5 h-3.5" />
            </button>
          )}
        </div>

        <button
          type="button"
          onClick={() => setShowFilterSheet(true)}
          aria-label="筛选路线"
          className="h-11 px-3.5 rounded-full border border-[var(--hairline)] bg-[var(--bg-surface)]/85 backdrop-blur-xl flex items-center gap-1.5 text-xs font-medium text-[var(--ink-primary)] shadow-lg active:scale-95 transition-transform shrink-0"
        >
          <SlidersHorizontal className="w-3.5 h-3.5" />
          <span>筛选{activeFilterCount > 0 ? ` (${activeFilterCount})` : ''}</span>
        </button>
      </div>

      {/* Regional Quick-Jump Strip */}
      {!selectedRoute && (
        <div className="absolute top-[68px] left-4 right-4 z-20 flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
          {MAP_REGION_PRESETS.map((preset) => {
            const active = activeRegionId === preset.id;
            return (
              <button
                key={preset.id}
                type="button"
                onClick={() => {
                  setActiveRegionId(preset.id);
                  setFocusBounds({
                    bounds: preset.bounds,
                    maxZoom: preset.maxZoom,
                    ts: Date.now(),
                  });
                }}
                className={`min-h-[34px] px-3 rounded-xl border text-[11px] font-medium whitespace-nowrap shrink-0 backdrop-blur-md shadow-sm transition-colors ${
                  active
                    ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                    : 'border-[var(--hairline)] bg-[var(--bg-surface)]/86 text-[var(--ink-primary)] hover:bg-[var(--bg-surface)]'
                }`}
              >
                {preset.label}
              </button>
            );
          })}
        </div>
      )}

      {/* Selected Route Quick-Preview Card */}
      {selectedRoute && (
        <div className="absolute top-[70px] left-4 right-4 z-20 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]/92 backdrop-blur-xl p-3.5 shadow-2xl flex items-center gap-3">
          <img
            src={selectedRoute.coverImage}
            alt={selectedRoute.name}
            referrerPolicy="no-referrer"
            className="w-16 h-16 rounded-xl object-cover shrink-0 dark:invert"
          />
          <div className="flex-1 min-w-0">
            <div className="flex items-center justify-between gap-2">
              <h3 className="font-serif-editorial text-sm font-semibold truncate text-[var(--ink-primary)]">
                {selectedRoute.name}
              </h3>
              <button
                type="button"
                onClick={() => setSelectedRouteId(null)}
                aria-label="关闭速览"
                className="p-1 text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
              >
                <X className="w-3.5 h-3.5" />
              </button>
            </div>
            <p className="text-[11px] text-[var(--ink-muted)] truncate mt-0.5">
              {selectedRoute.region} · {selectedRoute.distanceKm} km · {'★'.repeat(selectedRoute.difficulty)}
            </p>
            <div className="mt-2 flex items-center justify-between">
              <span className="text-[11px] font-mono-tabular text-[var(--ink-secondary)]">
                {isRouteUnlocked(selectedRoute)
                  ? '已解锁'
                  : selectedRoute.priceType === 'pro'
                  ? 'Pro 专属'
                  : `¥${selectedRoute.priceYuan}`}
              </span>
              <button
                type="button"
                onClick={() => openRouteDetail(selectedRoute.id)}
                className="px-3 py-1.5 rounded-full bg-[var(--cta-bg)] text-[var(--cta-ink)] text-[11px] font-medium active:scale-95 transition-transform"
              >
                查看详情
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Collapsible Bottom Frosted Carousel */}
      <div className="absolute bottom-[74px] left-0 right-0 z-20 px-4">
        <div className="flex items-center justify-between mb-2">
          <button
            type="button"
            onClick={() => setCarouselCollapsed((v) => !v)}
            className="px-3 py-1.5 rounded-full border border-[var(--hairline)] bg-[var(--bg-surface)]/85 backdrop-blur-xl text-[11px] font-medium text-[var(--ink-primary)] flex items-center gap-1.5 shadow-md"
          >
            <span>此区域 {visibleFilteredRoutes.length} 条路线</span>
            {carouselCollapsed ? (
              <ChevronUp className="w-3.5 h-3.5" />
            ) : (
              <ChevronDown className="w-3.5 h-3.5" />
            )}
          </button>
        </div>

        {!carouselCollapsed && (
          <div className="flex gap-2.5 overflow-x-auto no-scrollbar pb-1">
            {visibleFilteredRoutes.map((r) => {
              const unlocked = isRouteUnlocked(r);
              const isCompleted = completedRouteIds.includes(r.id);
              const isSelected = selectedRouteId === r.id;
              return (
                <button
                  key={r.id}
                  type="button"
                  onClick={() => {
                    setSelectedRouteId(r.id);
                    openRouteDetail(r.id);
                  }}
                  className={`shrink-0 w-[210px] rounded-2xl border p-2.5 text-left backdrop-blur-xl transition-all active:scale-[0.98] ${
                    isSelected
                      ? 'border-[var(--ink-primary)] bg-[var(--bg-surface)]/95'
                      : 'border-[var(--hairline)] bg-[var(--bg-surface)]/85'
                  }`}
                >
                  <div className="relative h-20 w-full rounded-xl overflow-hidden bg-[var(--bg-elevated)] mb-2">
                    <img
                      src={r.coverImage}
                      alt={r.name}
                      referrerPolicy="no-referrer"
                      className="w-full h-full object-cover scale-[1.2] dark:invert dark:opacity-85"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/50 to-transparent" />
                    <div className="absolute bottom-1.5 left-2 right-2 flex items-center justify-between text-[10px] text-white/90 font-mono-tabular">
                      <span>{r.distanceKm} km</span>
                      {!unlocked && <Lock className="w-3 h-3" />}
                      {isCompleted && <span>✓ 已走完</span>}
                    </div>
                  </div>
                  <p className="font-serif-editorial text-xs font-semibold truncate text-[var(--ink-primary)]">
                    {r.name}
                  </p>
                  <p className="text-[10px] text-[var(--ink-muted)] truncate mt-0.5">
                    {r.region} · {'★'.repeat(r.difficulty)}
                  </p>
                </button>
              );
            })}
          </div>
        )}
      </div>

      {/* Filter & Legend Bottom Sheet */}
      {showFilterSheet && (
        <div
          className="fixed inset-0 z-50 bg-black/55 backdrop-blur-sm flex items-end justify-center"
          onClick={() => setShowFilterSheet(false)}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-[430px] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-surface)] p-5 pb-8 space-y-5"
          >
            <div className="w-10 h-1 rounded-full bg-[var(--hairline)] mx-auto" />
            <div className="flex items-center justify-between">
              <h3 className="font-serif-editorial text-lg font-semibold">筛选与图例</h3>
              <button
                type="button"
                onClick={() => {
                  setRegionFilter('all');
                  setDiffFilter('all');
                  setPriceFilter('all');
                }}
                className="text-xs text-[var(--ink-muted)] hover:text-[var(--ink-primary)] min-h-[36px]"
              >
                重置
              </button>
            </div>

            <div className="space-y-3">
              <p className="text-xs font-medium text-[var(--ink-secondary)]">地区</p>
              <div className="flex gap-2">
                {[
                  { k: 'all', label: '全部地区' },
                  { k: 'china', label: '中国境内' },
                  { k: 'intl', label: '海外经典' },
                ].map((opt) => (
                  <button
                    key={opt.k}
                    type="button"
                    onClick={() => setRegionFilter(opt.k as typeof regionFilter)}
                    className={`px-3 py-2 rounded-xl text-xs border transition-colors ${
                      regionFilter === opt.k
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                        : 'border-[var(--hairline)] text-[var(--ink-secondary)]'
                    }`}
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="space-y-3">
              <p className="text-xs font-medium text-[var(--ink-secondary)]">难度等级</p>
              <div className="flex gap-2 flex-wrap">
                {[
                  { k: 'all', label: '全部' },
                  { k: 'easy', label: '入门 1-2★' },
                  { k: 'mid', label: '进阶 3★' },
                  { k: 'hard', label: '挑战 4-5★' },
                ].map((opt) => (
                  <button
                    key={opt.k}
                    type="button"
                    onClick={() => setDiffFilter(opt.k as typeof diffFilter)}
                    className={`px-3 py-2 rounded-xl text-xs border transition-colors ${
                      diffFilter === opt.k
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                        : 'border-[var(--hairline)] text-[var(--ink-secondary)]'
                    }`}
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="space-y-3">
              <p className="text-xs font-medium text-[var(--ink-secondary)]">解锁方式</p>
              <div className="flex gap-2">
                {[
                  { k: 'all', label: '全部' },
                  { k: 'free', label: '免费路线' },
                  { k: 'paid', label: '精品 / Pro' },
                ].map((opt) => (
                  <button
                    key={opt.k}
                    type="button"
                    onClick={() => setPriceFilter(opt.k as typeof priceFilter)}
                    className={`px-3 py-2 rounded-xl text-xs border transition-colors ${
                      priceFilter === opt.k
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                        : 'border-[var(--hairline)] text-[var(--ink-secondary)]'
                    }`}
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Map Legend */}
            <div className="pt-3 border-t border-[var(--hairline)] flex items-center justify-between text-[11px] text-[var(--ink-muted)]">
              <span className="flex items-center gap-1.5">
                <span className="inline-block w-4 h-[2px] bg-[var(--ink-primary)]" />
                已完成路线
              </span>
              <span className="flex items-center gap-1.5">
                <span className="inline-block w-4 border-t-2 border-dashed border-[var(--ink-muted)]" />
                待探索轨迹
              </span>
              <span>▲ 起点 · ✓ 抵达</span>
            </div>

            <button
              type="button"
              onClick={() => setShowFilterSheet(false)}
              className="w-full h-12 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] font-medium text-sm"
            >
              查看 {filteredRoutes.length} 条路线
            </button>
          </div>
        </div>
      )}
    </div>
  );
};
