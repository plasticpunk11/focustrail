import React, { useMemo, useState } from 'react';
import { Award, Binoculars, Check, Download, Lock, Mountain, Sparkles, X } from 'lucide-react';
import { ROUTES } from '../data/routes';
import { ACHIEVEMENTS } from '../data/achievements';
import { TRAIL_ENCOUNTERS } from '../data/encounters';
import { useAppStore } from '../store/useAppStore';
import { Route, TrailEncounter } from '../types/focustrail';
import { EncounterPostcard, renderPostcardDataUrl } from './EncounterPostcard';

export const SouvenirBookModal: React.FC = () => {
  const { state, showSouvenirBook, setShowSouvenirBook, openRouteDetail } = useAppStore();
  const [selectedRoute, setSelectedRoute] = useState<Route | null>(null);

  if (!showSouvenirBook) return null;

  return (
    <div
      className="fixed inset-0 z-50 bg-black/65 backdrop-blur-sm flex items-end justify-center"
      onClick={() => setShowSouvenirBook(false)}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[88dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">基地 · 陈列柜</p>
            <h2 className="font-serif-editorial text-lg font-semibold">
              纪念品收藏册 ({state.obtainedSouvenirIds.length}/{ROUTES.length})
            </h2>
          </div>
          <button
            type="button"
            onClick={() => setShowSouvenirBook(false)}
            aria-label="关闭收藏册"
            className="w-9 h-9 rounded-full border border-[var(--hairline)] flex items-center justify-center"
          >
            <X className="w-4 h-4" />
          </button>
        </header>

        <div className="flex-1 overflow-y-auto p-5">
          {selectedRoute ? (
            <div className="space-y-4">
              <button
                type="button"
                onClick={() => setSelectedRoute(null)}
                className="text-xs text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
              >
                ← 返回全部纪念品
              </button>
              <div className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-6 text-center space-y-3">
                <div className="w-16 h-16 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-elevated)] mx-auto flex items-center justify-center">
                  <Sparkles className="w-7 h-7" />
                </div>
                <p className="text-[11px] font-mono-tabular text-[var(--ink-muted)]">
                  {selectedRoute.souvenir.subtitle}
                </p>
                <h3 className="font-serif-editorial text-2xl font-semibold">
                  {selectedRoute.souvenir.name}
                </h3>
                <p className="text-xs text-[var(--ink-secondary)] leading-relaxed">
                  {selectedRoute.souvenir.story}
                </p>
                <button
                  type="button"
                  onClick={() => {
                    setShowSouvenirBook(false);
                    openRouteDetail(selectedRoute.id);
                  }}
                  className="mt-2 px-4 py-2 rounded-full border border-[var(--hairline)] text-xs font-medium"
                >
                  查看对应路线：{selectedRoute.name}
                </button>
              </div>
            </div>
          ) : (
            <div className="grid grid-cols-2 gap-3">
              {ROUTES.map((r) => {
                const owned = state.obtainedSouvenirIds.includes(r.souvenir.id);
                return (
                  <button
                    key={r.id}
                    type="button"
                    onClick={() => {
                      if (owned) setSelectedRoute(r);
                      else {
                        setShowSouvenirBook(false);
                        openRouteDetail(r.id);
                      }
                    }}
                    className={`rounded-2xl border p-4 text-left space-y-2.5 transition-all active:scale-[0.98] ${
                      owned
                        ? 'border-[var(--hairline)] bg-[var(--bg-surface)]'
                        : 'border-[var(--hairline)] bg-[var(--bg-elevated)]/40 opacity-70'
                    }`}
                  >
                    <div className="w-10 h-10 rounded-xl border border-[var(--hairline)] flex items-center justify-center">
                      {owned ? <Sparkles className="w-4 h-4" /> : <Lock className="w-4 h-4 text-[var(--ink-muted)]" />}
                    </div>
                    <div>
                      <p className="font-serif-editorial text-sm font-semibold truncate">
                        {owned ? r.souvenir.name : '未获得纪念品'}
                      </p>
                      <p className="text-[11px] text-[var(--ink-muted)] truncate mt-0.5">
                        {owned ? r.souvenir.subtitle : `走完「${r.name}」解锁`}
                      </p>
                    </div>
                  </button>
                );
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export const AchievementBookModal: React.FC = () => {
  const { showAchievementBook, setShowAchievementBook, achievementProgress } = useAppStore();

  if (!showAchievementBook) return null;

  return (
    <div
      className="fixed inset-0 z-50 bg-black/65 backdrop-blur-sm flex items-end justify-center"
      onClick={() => setShowAchievementBook(false)}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[85dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">壁炉微光 · 历程印记</p>
            <h2 className="font-serif-editorial text-lg font-semibold">成就图鉴</h2>
          </div>
          <button
            type="button"
            onClick={() => setShowAchievementBook(false)}
            aria-label="关闭成就图鉴"
            className="w-9 h-9 rounded-full border border-[var(--hairline)] flex items-center justify-center"
          >
            <X className="w-4 h-4" />
          </button>
        </header>

        <div className="flex-1 overflow-y-auto p-5 space-y-3">
          {ACHIEVEMENTS.map((ach) => {
            const prog = achievementProgress.find((p) => p.id === ach.id);
            const cur = prog?.current ?? 0;
            const unlocked = prog?.unlocked ?? false;
            const pct = Math.min(100, (cur / ach.target) * 100);

            return (
              <div
                key={ach.id}
                className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-2.5"
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-start gap-3">
                    <div
                      className={`w-9 h-9 rounded-xl border flex items-center justify-center shrink-0 ${
                        unlocked
                          ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                          : 'border-[var(--hairline)] text-[var(--ink-muted)]'
                      }`}
                    >
                      {unlocked ? <Check className="w-4 h-4" /> : <Award className="w-4 h-4" />}
                    </div>
                    <div>
                      <h3 className="text-sm font-semibold">{ach.title}</h3>
                      <p className="text-xs text-[var(--ink-muted)] mt-0.5">{ach.description}</p>
                    </div>
                  </div>
                  <span className="font-mono-tabular text-xs text-[var(--ink-secondary)] shrink-0">
                    {cur}/{ach.target} {ach.unit}
                  </span>
                </div>
                <div className="w-full h-1 rounded-full bg-[var(--bg-elevated)] overflow-hidden">
                  <div
                    className="h-full bg-[var(--ink-primary)] transition-all"
                    style={{ width: `${pct}%` }}
                  />
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
};

type EncounterFilter = 'all' | 'wildlife' | 'vista' | 'unlocked';

export const EncounterBookModal: React.FC = () => {
  const { state, showEncounterBook, setShowEncounterBook, openRouteDetail } = useAppStore();
  const [filter, setFilter] = useState<EncounterFilter>('all');
  const [selectedEncounter, setSelectedEncounter] = useState<TrailEncounter | null>(null);

  const unlockedMap = useMemo(() => {
    const map = new Map<string, string>();
    state.unlockedEncounters.forEach((item) => {
      map.set(item.encounterId, item.obtainedAt);
    });
    return map;
  }, [state.unlockedEncounters]);

  const filteredEncounters = useMemo(() => {
    return TRAIL_ENCOUNTERS.filter((enc) => {
      if (filter === 'wildlife') return enc.kind === 'wildlife';
      if (filter === 'vista') return enc.kind === 'vista';
      if (filter === 'unlocked') return unlockedMap.has(enc.id);
      return true;
    });
  }, [filter, unlockedMap]);

  if (!showEncounterBook) return null;

  const handleDownloadPostcard = (enc: TrailEncounter) => {
    const route = ROUTES.find((r) => r.id === enc.routeId);
    const dataUrl = renderPostcardDataUrl(
      enc,
      route?.name ?? '山野路线',
      state.settings.nickname
    );
    if (!dataUrl) return;
    const link = document.createElement('a');
    link.href = dataUrl;
    link.download = `focustrail-${enc.id}.png`;
    link.click();
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/65 backdrop-blur-sm flex items-end justify-center"
      onClick={() => setShowEncounterBook(false)}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[88dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between gap-3">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">基地 · 明信片架</p>
            <h2 className="font-serif-editorial text-lg font-semibold">
              奇遇明信片册 ({state.unlockedEncounters.length}/{TRAIL_ENCOUNTERS.length})
            </h2>
          </div>
          <button
            type="button"
            onClick={() => setShowEncounterBook(false)}
            aria-label="关闭奇遇明信片册"
            className="w-9 h-9 rounded-full border border-[var(--hairline)] flex items-center justify-center shrink-0"
          >
            <X className="w-4 h-4" />
          </button>
        </header>

        <div className="flex-1 overflow-y-auto p-5 space-y-4">
          {selectedEncounter ? (
            (() => {
              const route = ROUTES.find((r) => r.id === selectedEncounter.routeId);
              const obtainedAt = unlockedMap.get(selectedEncounter.id);
              return (
                <div className="space-y-4">
                  <div className="flex items-center justify-between">
                    <button
                      type="button"
                      onClick={() => setSelectedEncounter(null)}
                      className="min-h-[36px] text-xs text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
                    >
                      ← 返回明信片架
                    </button>
                    <button
                      type="button"
                      onClick={() => handleDownloadPostcard(selectedEncounter)}
                      className="min-h-[36px] px-3 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs font-medium flex items-center gap-1.5 whitespace-nowrap"
                    >
                      <Download className="w-3.5 h-3.5" />
                      <span>保存明信片 PNG</span>
                    </button>
                  </div>

                  <EncounterPostcard
                    encounter={selectedEncounter}
                    routeName={route?.name}
                    obtainedAt={obtainedAt}
                  />

                  {route && (
                    <button
                      type="button"
                      onClick={() => {
                        setShowEncounterBook(false);
                        openRouteDetail(route.id);
                      }}
                      className="w-full min-h-[44px] rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs font-medium text-[var(--ink-primary)]"
                    >
                      查看对应路线：{route.name} →
                    </button>
                  )}
                </div>
              );
            })()
          ) : (
            <>
              <div className="grid grid-cols-4 gap-1 p-1 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]">
                {(
                  [
                    { key: 'all', label: '全部' },
                    { key: 'wildlife', label: '野生物' },
                    { key: 'vista', label: '风景' },
                    { key: 'unlocked', label: '已解锁' },
                  ] as const
                ).map((item) => (
                  <button
                    key={item.key}
                    type="button"
                    onClick={() => setFilter(item.key)}
                    className={`min-h-[36px] rounded-xl text-xs font-medium transition-colors whitespace-nowrap ${
                      filter === item.key
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                        : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
                    }`}
                  >
                    {item.label}
                  </button>
                ))}
              </div>

              {filteredEncounters.length === 0 ? (
                <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-8 text-center space-y-2">
                  <Binoculars className="w-6 h-6 mx-auto text-[var(--ink-muted)]" />
                  <p className="text-sm font-medium">暂无已解锁的明信片</p>
                  <p className="text-xs text-[var(--ink-muted)]">
                    每次专注抵达路线沿途里程碑时，将自动收录野生物与山野风景明信片。
                  </p>
                </div>
              ) : (
                <div className="grid grid-cols-2 gap-3">
                  {filteredEncounters.map((enc) => {
                    const obtainedAt = unlockedMap.get(enc.id);
                    const route = ROUTES.find((r) => r.id === enc.routeId);
                    if (obtainedAt) {
                      return (
                        <button
                          key={enc.id}
                          type="button"
                          onClick={() => setSelectedEncounter(enc)}
                          className="text-left active:scale-[0.98] transition-transform"
                        >
                          <EncounterPostcard
                            encounter={enc}
                            routeName={route?.name}
                            obtainedAt={obtainedAt}
                            compact
                          />
                        </button>
                      );
                    }

                    return (
                      <button
                        key={enc.id}
                        type="button"
                        onClick={() => {
                          setShowEncounterBook(false);
                          openRouteDetail(enc.routeId);
                        }}
                        className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-elevated)]/40 p-3.5 text-left flex flex-col justify-between h-32 opacity-75 active:scale-[0.98] transition-transform"
                      >
                        <div className="flex items-center justify-between text-[11px] text-[var(--ink-muted)]">
                          {enc.kind === 'wildlife' ? (
                            <Binoculars className="w-3.5 h-3.5" />
                          ) : (
                            <Mountain className="w-3.5 h-3.5" />
                          )}
                          <Lock className="w-3.5 h-3.5" />
                        </div>
                        <div className="space-y-1">
                          <p className="font-serif-editorial text-xs font-semibold text-[var(--ink-secondary)]">
                            未邂逅{enc.kind === 'wildlife' ? '生灵' : '胜景'}
                          </p>
                          <p className="text-[10px] text-[var(--ink-muted)] leading-snug line-clamp-2">
                            抵达「{route?.name ?? '山路'} · {enc.milestoneName}」解锁
                          </p>
                        </div>
                      </button>
                    );
                  })}
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};

