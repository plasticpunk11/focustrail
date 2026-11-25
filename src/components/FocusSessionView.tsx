import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  AlertTriangle,
  Binoculars,
  CloudRain,
  Compass,
  Flame,
  MoreHorizontal,
  Pause,
  Play,
  Square,
  Volume2,
  VolumeX,
  Waves,
  Wind,
  Zap,
} from 'lucide-react';
import { ROUTES } from '../data/routes';
import { getEncounterForMilestone } from '../data/encounters';
import {
  getSegmentIndexForProgress,
  getWeatherForRouteElevation,
  pickPendingMomentIfDue,
} from '../data/trailJournals';
import { useAppStore } from '../store/useAppStore';
import {
  AmbientMixLevels,
  AmbientSoundChannel,
  PendingMoment,
} from '../types/focustrail';
import { ambientAudio } from '../utils/ambientAudio';
import {
  buildCumulativeTrack,
  formatDistance,
  formatTimerMMSS,
  getPositionAtMeters,
} from '../utils/geo';
import { FocusTrailMap25D } from './FocusTrailMap25D';

const SOUND_CHANNELS: {
  key: AmbientSoundChannel;
  label: string;
  Icon: React.FC<{ className?: string }>;
}[] = [
  { key: 'wind', label: '山风', Icon: Wind },
  { key: 'stream', label: '溪流', Icon: Waves },
  { key: 'campfire', label: '营火', Icon: Flame },
  { key: 'rain', label: '细雨', Icon: CloudRain },
];

function getAltitudeWeather(ele: number): string {
  if (ele >= 4500) return '极地稀薄罡风';
  if (ele >= 3200) return '高寒清冽云线';
  if (ele >= 1800) return '山脊薄雾微风';
  if (ele >= 800) return '苍翠林间微凉';
  return '晴朗谷地微风';
}

export const FocusSessionView: React.FC = () => {
  const {
    state,
    runningFocus,
    closeFocusSession,
    settleFocusSession,
    setSettlementResult,
    saveFocusSnapshot,
    clearFocusSnapshot,
    updateSettings,
  } = useAppStore();

  const route = useMemo(
    () => (runningFocus ? ROUTES.find((r) => r.id === runningFocus.routeId) ?? null : null),
    [runningFocus]
  );

  const track = useMemo(
    () => (route ? buildCumulativeTrack(route.coordinates, route.distanceKm) : null),
    [route]
  );

  const existingTrek = useMemo(
    () =>
      route
        ? state.treks.find((t) => t.routeId === route.id && t.status !== 'finished') ?? null
        : null,
    [route, state.treks]
  );

  const baseWalkedMeters = existingTrek?.walkedMeters ?? 0;
  const restored = runningFocus?.restoredSnapshot;

  const [effectiveSeconds, setEffectiveSeconds] = useState(
    restored ? restored.effectiveSeconds : 0
  );
  const [pauseSeconds, setPauseSeconds] = useState(restored ? restored.pauseSeconds : 0);
  const [distractSeconds, setDistractSeconds] = useState(
    restored ? restored.distractSeconds : 0
  );
  const [distractCount, setDistractCount] = useState(restored ? restored.distractCount : 0);
  const [isPaused, setIsPaused] = useState(false);
  const [distractBanner, setDistractBanner] = useState<string | null>(null);
  const [encounterToast, setEncounterToast] = useState<{
    title: string;
    subtitle: string;
    milestoneName: string;
  } | null>(null);

  const [pendingMoments, setPendingMoments] = useState<PendingMoment[]>(
    restored?.pendingMoments ?? []
  );
  const pendingMomentsRef = useRef<PendingMoment[]>(pendingMoments);
  pendingMomentsRef.current = pendingMoments;
  const [momentWhisper, setMomentWhisper] = useState<string | null>(null);

  const [speedMultiplier, setSpeedMultiplier] = useState<1 | 60>(
    runningFocus?.config.demoSpeedMultiplier ?? 1
  );
  const [ambientMix, setAmbientMix] = useState<AmbientMixLevels>(
    runningFocus?.config.ambientMix ?? { wind: 0, stream: 0, campfire: 0, rain: 0 }
  );
  const [soundMuted, setSoundMuted] = useState(false);
  const [showMixerPopover, setShowMixerPopover] = useState(false);

  const [targetReachedPrompt, setTargetReachedPrompt] = useState(false);
  const [overtimeAccepted, setOvertimeAccepted] = useState(false);

  const [showMoreMenu, setShowMoreMenu] = useState(false);
  const [showEndConfirm, setShowEndConfirm] = useState(false);
  const [abandonSlide, setAbandonSlide] = useState(0);

  const sessionStartedAtRef = useRef<string>(
    restored?.sessionStartedAtIso ?? new Date().toISOString()
  );
  const hiddenAtRef = useRef<number | null>(null);
  const lastAnnouncedMilestoneRef = useRef<number>(-1);
  const targetChimeFiredRef = useRef(false);
  const whisperTimerRef = useRef<number | null>(null);

  // Wall-clock anchor for accurate calibration across browser throttling
  const lastWallTickRef = useRef<number>(Date.now());
  const fractionalSecRef = useRef<number>(0);

  const timerMode = runningFocus?.config.timerMode ?? 'countdown';
  const convertRate = runningFocus?.config.convertRate ?? 100;
  const targetSeconds = (runningFocus?.config.durationMinutes ?? 25) * 60;

  const activeTag = useMemo(
    () => state.focusTags.find((t) => t.id === runningFocus?.config.tagId) ?? state.focusTags[0],
    [state.focusTags, runningFocus?.config.tagId]
  );

  // Manage multi-track ambient sound
  useEffect(() => {
    if (!runningFocus) return;
    if (!soundMuted) {
      ambientAudio.setMix(ambientMix);
    } else {
      ambientAudio.setMix({ wind: 0, stream: 0, campfire: 0, rain: 0 });
    }
    return () => ambientAudio.stop();
  }, [runningFocus, soundMuted, ambientMix]);

  // Reset wall-clock anchor whenever pause state or speed changes
  useEffect(() => {
    lastWallTickRef.current = Date.now();
  }, [isPaused, speedMultiplier]);

  // Wall-clock calibrated timer tick (immune to background timer throttling)
  useEffect(() => {
    if (!runningFocus || !route) return;
    const intervalMs = speedMultiplier === 60 ? 250 : 500;

    const timer = window.setInterval(() => {
      const now = Date.now();
      const realDeltaSec = Math.max(0, (now - lastWallTickRef.current) / 1000);
      lastWallTickRef.current = now;

      if (isPaused) {
        fractionalSecRef.current += realDeltaSec;
        const whole = Math.floor(fractionalSecRef.current);
        if (whole >= 1) {
          fractionalSecRef.current -= whole;
          setPauseSeconds((p) => p + whole);
        }
        return;
      }

      const scaledDelta = realDeltaSec * speedMultiplier;
      fractionalSecRef.current += scaledDelta;
      const whole = Math.floor(fractionalSecRef.current);
      if (whole >= 1) {
        fractionalSecRef.current -= whole;
        setEffectiveSeconds((s) => s + whole);
      }
    }, intervalMs);

    return () => clearInterval(timer);
  }, [runningFocus, route, isPaused, speedMultiplier]);

  // Periodically save active session snapshot for crash/reload recovery
  useEffect(() => {
    if (!runningFocus) return;
    if (effectiveSeconds <= 0) return;
    const t = window.setTimeout(() => {
      saveFocusSnapshot({
        routeId: runningFocus.routeId,
        config: runningFocus.config,
        sessionStartedAtIso: sessionStartedAtRef.current,
        effectiveSeconds,
        pauseSeconds,
        distractSeconds,
        distractCount,
        savedAtMs: Date.now(),
        pendingMoments: pendingMomentsRef.current,
      });
    }, 1000);
    return () => clearTimeout(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [Math.floor(effectiveSeconds / 5)]);

  // Gentle visibilitychange distraction monitor (does NOT clear progress)
  useEffect(() => {
    if (!runningFocus || !runningFocus.config.focusModeSync) return;
    const grace = state.settings.graceSeconds;
    if (grace <= 0) return;

    const onVisChange = () => {
      if (document.hidden) {
        hiddenAtRef.current = Date.now();
      } else if (hiddenAtRef.current !== null) {
        const awaySec = Math.round((Date.now() - hiddenAtRef.current) / 1000);
        hiddenAtRef.current = null;
        if (awaySec > grace) {
          // Roll back any unpaused wall time accumulated while away past grace
          setIsPaused(true);
          setDistractCount((c) => c + 1);
          setDistractSeconds((d) => d + awaySec);
          setEffectiveSeconds((s) => Math.max(0, s - awaySec * speedMultiplier));
          lastWallTickRef.current = Date.now();
          setDistractBanner(`刚刚离开页面 ${awaySec} 秒，已温和暂停，点击继续前行`);
        }
      }
    };

    document.addEventListener('visibilitychange', onVisChange);
    return () => document.removeEventListener('visibilitychange', onVisChange);
  }, [runningFocus, state.settings.graceSeconds, speedMultiplier]);

  const sessionMeters = (effectiveSeconds / 60) * convertRate;
  const totalRouteMeters = (route?.distanceKm ?? 1) * 1000;
  const currentWalkedMeters = Math.min(totalRouteMeters, baseWalkedMeters + sessionMeters);
  const totalProgressPct = Math.min(100, (currentWalkedMeters / totalRouteMeters) * 100);

  const currentGeoPos = useMemo(() => {
    if (!track) return { lat: 0, lng: 0, ele: 0, segmentIndex: 0 };
    return getPositionAtMeters(track, currentWalkedMeters);
  }, [track, currentWalkedMeters]);

  // Trigger understated pure-text journey journal/photo moment without breaking focus
  useEffect(() => {
    if (!route || isPaused) return;
    const nextMoment = pickPendingMomentIfDue({
      route,
      effectiveSeconds,
      currentWalkedMeters,
      currentElevationM: currentGeoPos.ele,
      existingMoments: pendingMomentsRef.current,
    });
    if (nextMoment) {
      const updated = [...pendingMomentsRef.current, nextMoment];
      pendingMomentsRef.current = updated;
      setPendingMoments(updated);
      setMomentWhisper(nextMoment.briefHint);
      if (whisperTimerRef.current !== null) {
        clearTimeout(whisperTimerRef.current);
      }
      whisperTimerRef.current = window.setTimeout(() => {
        setMomentWhisper(null);
      }, 4500);
    }
  }, [route, isPaused, effectiveSeconds, currentWalkedMeters, currentGeoPos.ele]);

  useEffect(() => {
    return () => {
      if (whisperTimerRef.current !== null) clearTimeout(whisperTimerRef.current);
    };
  }, []);

  // Trigger milestone encounter toast + chime when crossing landmarks live
  useEffect(() => {
    if (!route) return;
    route.milestones.forEach((m, idx) => {
      if (
        idx > 0 &&
        idx > lastAnnouncedMilestoneRef.current &&
        currentWalkedMeters >= m.km * 1000 - 1 &&
        baseWalkedMeters < m.km * 1000 - 1
      ) {
        lastAnnouncedMilestoneRef.current = idx;
        const enc = getEncounterForMilestone(route.id, idx);
        ambientAudio.playMilestoneChime();
        setEncounterToast({
          title: enc ? `奇遇解锁：${enc.title}` : `已抵达里程碑「${m.name}」`,
          subtitle: enc ? `${m.name} · 结束后可查看明信片` : m.note,
          milestoneName: m.name,
        });
        setTimeout(() => setEncounterToast(null), 4500);
      }
    });
  }, [route, currentWalkedMeters, baseWalkedMeters]);

  // Handle route finish or countdown target reached
  useEffect(() => {
    if (!runningFocus || !route) return;
    if (currentWalkedMeters >= totalRouteMeters) {
      ambientAudio.playCompletionChime();
      handleFinishSession(false);
      return;
    }

    if (
      timerMode === 'countdown' &&
      effectiveSeconds >= targetSeconds &&
      !targetChimeFiredRef.current
    ) {
      targetChimeFiredRef.current = true;
      ambientAudio.playCompletionChime();
      if (typeof Notification !== 'undefined' && Notification.permission === 'granted') {
        try {
          new Notification('FocusTrail · 本程目标已达成', {
            body: `已完成 ${runningFocus.config.durationMinutes} 分钟专注，点击结算或继续前行。`,
          });
        } catch {
          // ignore
        }
      }
      if (!overtimeAccepted) {
        setTargetReachedPrompt(true);
      }
    }

    if (timerMode === 'countup' && effectiveSeconds >= 240 * 60) {
      handleFinishSession(false);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [currentWalkedMeters, effectiveSeconds, timerMode, overtimeAccepted]);

  if (!runningFocus || !route) return null;

  const nextMilestone = route.milestones.find((m) => m.km * 1000 > currentWalkedMeters + 1);

  const handleFinishSession = (abandoned: boolean) => {
    ambientAudio.stop();
    clearFocusSnapshot();
    const res = settleFocusSession({
      routeId: route.id,
      effectiveSeconds: Math.max(effectiveSeconds, abandoned ? effectiveSeconds : 1),
      pauseSeconds,
      distractSeconds,
      distractCount,
      convertRate,
      tagId: runningFocus.config.tagId,
      timerMode,
      plannedSeconds: timerMode === 'countdown' ? targetSeconds : undefined,
      startedAtIso: sessionStartedAtRef.current,
      abandoned,
      pendingMoments: pendingMomentsRef.current,
    });
    closeFocusSession();
    setSettlementResult(res);
  };

  const displaySeconds =
    timerMode === 'countdown'
      ? overtimeAccepted || effectiveSeconds > targetSeconds
        ? effectiveSeconds - targetSeconds
        : Math.max(0, targetSeconds - effectiveSeconds)
      : effectiveSeconds;

  const isOvertime = timerMode === 'countdown' && effectiveSeconds > targetSeconds;
  const hasAnySound = Object.values(ambientMix).some((v) => v > 0.05);

  const segIdx = getSegmentIndexForProgress(currentWalkedMeters, totalRouteMeters);
  const liveWeather = getWeatherForRouteElevation(route.id, currentGeoPos.ele, segIdx);
  const journalCount = pendingMoments.filter((m) => m.kind === 'journal').length;
  const photoCount = pendingMoments.filter((m) => m.kind === 'photo').length;
  const momentSummaryParts: string[] = [];
  if (journalCount > 0) momentSummaryParts.push(`已记 ${journalCount} 篇随笔`);
  if (photoCount > 0) momentSummaryParts.push(`拍下 ${photoCount} 张照片`);

  return (
    <div className="fixed inset-0 z-50 flex justify-center bg-[var(--bg-canvas)]">
      <div className="relative w-full max-w-[430px] h-[100dvh] flex flex-col bg-[var(--bg-canvas)] overflow-hidden">
        {/* Top Minimal Status Strip */}
        <header className="shrink-0 h-12 px-4 flex items-center justify-between border-b border-[var(--hairline)] bg-[var(--bg-canvas)] z-20">
          <div className="min-w-0">
            <p className="text-xs font-medium truncate">
              {route.name}
              {nextMilestone ? ` · 下一站 ${nextMilestone.name}` : ' · 冲刺终点'}
            </p>
          </div>
          <div className="flex items-center gap-1 shrink-0">
            <button
              type="button"
              onClick={() => setSpeedMultiplier((m) => (m === 1 ? 60 : 1))}
              title="切换演示倍速"
              className={`h-8 px-2.5 rounded-full border text-[11px] font-mono-tabular flex items-center gap-1 transition-colors ${
                speedMultiplier === 60
                  ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                  : 'border-[var(--hairline)] text-[var(--ink-muted)]'
              }`}
            >
              <Zap className="w-3 h-3" />
              <span>{speedMultiplier}×</span>
            </button>

            <button
              type="button"
              onClick={() => setShowMixerPopover((v) => !v)}
              aria-label="环境音混音"
              className={`w-8 h-8 rounded-full flex items-center justify-center transition-colors ${
                hasAnySound && !soundMuted
                  ? 'text-[var(--ink-primary)]'
                  : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
              }`}
            >
              {soundMuted || !hasAnySound ? (
                <VolumeX className="w-4 h-4" />
              ) : (
                <Volume2 className="w-4 h-4" />
              )}
            </button>

            <button
              type="button"
              onClick={() => setShowMoreMenu(true)}
              aria-label="更多选项"
              className="w-8 h-8 rounded-full flex items-center justify-center text-[var(--ink-muted)] hover:text-[var(--ink-primary)]"
            >
              <MoreHorizontal className="w-4 h-4" />
            </button>
          </div>
        </header>

        {/* Live Ambient Mixer Popover */}
        {showMixerPopover && (
          <div className="absolute top-13 right-4 left-4 z-30 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]/95 backdrop-blur-md p-4 shadow-2xl space-y-3">
            <div className="flex items-center justify-between text-xs">
              <span className="font-medium">环境音混音台</span>
              <div className="flex items-center gap-3">
                <button
                  type="button"
                  onClick={() => setSoundMuted((m) => !m)}
                  className="text-[11px] underline text-[var(--ink-muted)]"
                >
                  {soundMuted ? '取消静音' : '全部静音'}
                </button>
                <button
                  type="button"
                  onClick={() => setShowMixerPopover(false)}
                  className="text-[11px] text-[var(--ink-primary)] font-medium"
                >
                  完成
                </button>
              </div>
            </div>
            <div className="space-y-2">
              {SOUND_CHANNELS.map(({ key, label, Icon }) => (
                <div key={key} className="flex items-center gap-2.5 text-xs">
                  <Icon className="w-3.5 h-3.5 text-[var(--ink-muted)] shrink-0" />
                  <span className="w-8 shrink-0">{label}</span>
                  <input
                    type="range"
                    min={0}
                    max={1}
                    step={0.05}
                    value={ambientMix[key]}
                    onChange={(e) => {
                      setSoundMuted(false);
                      setAmbientMix((prev) => ({
                        ...prev,
                        [key]: Number(e.target.value),
                      }));
                    }}
                    className="flex-1 accent-[var(--ink-primary)]"
                  />
                  <span className="w-8 text-right font-mono-tabular text-[11px] text-[var(--ink-muted)]">
                    {Math.round(ambientMix[key] * 100)}%
                  </span>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Distraction / Milestone Encounter Floating Banners */}
        {distractBanner && (
          <div className="absolute top-14 left-4 right-4 z-30 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]/95 backdrop-blur-md px-3.5 py-2.5 flex items-center justify-between gap-2 text-xs shadow-xl">
            <span className="flex items-center gap-2">
              <AlertTriangle className="w-4 h-4 shrink-0" />
              <span>{distractBanner}</span>
            </span>
            <button
              type="button"
              onClick={() => setDistractBanner(null)}
              className="text-[11px] underline shrink-0"
            >
              知道了
            </button>
          </div>
        )}

        {encounterToast && (
          <div className="absolute top-14 left-4 right-4 z-30 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] px-4 py-3 flex items-center gap-3 shadow-xl">
            <Binoculars className="w-4 h-4 shrink-0" />
            <div className="min-w-0">
              <p className="text-xs font-semibold truncate">{encounterToast.title}</p>
              <p className="text-[11px] opacity-80 truncate">{encounterToast.subtitle}</p>
            </div>
          </div>
        )}

        {/* Countdown Target Reached Banner (allows seamless overtime flow or immediate camp settlement) */}
        {targetReachedPrompt && (
          <div className="absolute top-14 left-4 right-4 z-30 rounded-2xl border border-[var(--ink-primary)]/40 bg-[var(--bg-surface)]/95 backdrop-blur-md p-3.5 shadow-2xl space-y-2.5">
            <p className="text-xs font-semibold">
              已达成 {runningFocus.config.durationMinutes} 分钟目标！
            </p>
            <p className="text-[11px] text-[var(--ink-muted)]">
              旅者仍在山路上等待你的决定：现在扎营结算，或继续心流加班积累更多里程。
            </p>
            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={() => {
                  setTargetReachedPrompt(false);
                  setOvertimeAccepted(true);
                }}
                className="h-9 rounded-xl border border-[var(--hairline)] text-xs font-medium"
              >
                继续心流前行
              </button>
              <button
                type="button"
                onClick={() => handleFinishSession(false)}
                className="h-9 rounded-xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium"
              >
                扎营并结算
              </button>
            </div>
          </div>
        )}

        {/* 58% Live 2.5D Stylized Tilted Map Viewport */}
        <div className="relative h-[58%] w-full shrink-0 border-b border-[var(--hairline)]">
          <FocusTrailMap25D
            route={route}
            walkedMeters={currentWalkedMeters}
            theme={state.settings.theme}
            mapStyle={state.settings.mapStyle}
            onChangeMapStyle={(mapStyle) => updateSettings({ mapStyle })}
            highAnim={state.settings.animationQuality === 'high'}
          />

          {/* Live Sensory Strip (Elevation + Local Weather) */}
          <div className="pointer-events-none absolute bottom-3 left-3 z-20 rounded-xl bg-[var(--bg-surface)]/88 backdrop-blur-md border border-[var(--hairline)] px-3 py-1.5 flex items-center gap-2 text-[11px] text-[var(--ink-primary)] shadow-md">
            <Compass className="w-3.5 h-3.5 text-[var(--ink-muted)]" />
            <span className="font-mono-tabular">海拔 {currentGeoPos.ele}m</span>
            <span className="text-[var(--ink-muted)]">·</span>
            <span className="text-[var(--ink-secondary)]">
              {liveWeather || getAltitudeWeather(currentGeoPos.ele)}
            </span>
          </div>

          {isPaused && (
            <div className="absolute inset-0 z-20 bg-black/55 backdrop-blur-[2px] flex flex-col items-center justify-center text-white space-y-2">
              <p className="font-serif-editorial text-xl font-semibold">已暂停行进</p>
              <p className="text-xs text-white/70">旅者正在原地休整，点击继续按钮恢复</p>
            </div>
          )}

          {/* Horizontal Route Progress Bar pinned along bottom edge of map */}
          <div className="absolute bottom-0 left-0 right-0 h-1 bg-[var(--bg-elevated)] z-20">
            <div
              className="h-full bg-sky-500 dark:bg-sky-400 transition-all duration-300"
              style={{ width: `${totalProgressPct}%` }}
            />
          </div>
        </div>

        {/* Lower Central Timer, Pure-Text Whisper & Minimal Controls */}
        <div className="flex-1 px-6 py-4 flex flex-col items-center justify-between">
          <div className="text-center space-y-1.5 w-full">
            <p className="text-[11px] text-[var(--ink-muted)]">
              {activeTag?.name ?? '深度工作'} ·{' '}
              {timerMode === 'countdown'
                ? isOvertime
                  ? '心流加班中'
                  : `目标 ${runningFocus.config.durationMinutes} 分钟`
                : '自由正计时'}{' '}
              · {convertRate}m/分
            </p>
            <div className="font-mono-tabular text-[50px] leading-none font-semibold tracking-tight text-[var(--ink-primary)]">
              {isOvertime ? `+${formatTimerMMSS(displaySeconds)}` : formatTimerMMSS(displaySeconds)}
            </div>
            <p className="font-mono-tabular text-xs text-[var(--ink-secondary)] pt-0.5">
              本次已走 +{formatDistance(sessionMeters)} · 总进度 {totalProgressPct.toFixed(1)}%
            </p>

            {/* Quiet pure-text journey whisper / non-distracting counter */}
            <div className="min-h-[20px] flex items-center justify-center pt-0.5">
              {momentWhisper ? (
                <p className="text-[11px] text-[var(--ink-primary)] truncate max-w-full transition-opacity duration-300">
                  {momentWhisper}
                </p>
              ) : momentSummaryParts.length > 0 ? (
                <p className="text-[11px] text-[var(--ink-muted)] truncate max-w-full">
                  {momentSummaryParts.join(' · ')}（结束后可查看）
                </p>
              ) : (
                <p className="text-[11px] text-[var(--ink-muted)]/70">
                  保持专注前行，沿途经历将在结束后为你整理呈现
                </p>
              )}
            </div>
          </div>

          {/* Primary Action Buttons */}
          <div className="w-full grid grid-cols-2 gap-3 pb-2">
            <button
              type="button"
              onClick={() => {
                setIsPaused((p) => !p);
                setDistractBanner(null);
              }}
              className="h-12 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-primary)] font-medium text-sm flex items-center justify-center gap-2 active:scale-[0.98] transition-transform"
            >
              {isPaused ? (
                <>
                  <Play className="w-4 h-4" />
                  <span>继续行进</span>
                </>
              ) : (
                <>
                  <Pause className="w-4 h-4" />
                  <span>暂停</span>
                </>
              )}
            </button>

            <button
              type="button"
              onClick={() => setShowEndConfirm(true)}
              className="h-12 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] font-medium text-sm flex items-center justify-center gap-2 active:scale-[0.98] transition-transform"
            >
              <Square className="w-3.5 h-3.5" />
              <span>结束专注</span>
            </button>
          </div>
        </div>

        {/* End & Settle Confirmation Dialog */}
        {showEndConfirm && (
          <div
            className="absolute inset-0 z-40 bg-black/65 backdrop-blur-sm flex items-center justify-center px-6"
            onClick={() => setShowEndConfirm(false)}
          >
            <div
              onClick={(e) => e.stopPropagation()}
              className="w-full rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-4"
            >
              <h3 className="font-serif-editorial text-lg font-semibold">结束并结算本次专注？</h3>
              <p className="text-xs text-[var(--ink-secondary)] leading-relaxed">
                本次「{activeTag?.name ?? '深度工作'}」有效专注{' '}
                {Math.max(1, Math.round(effectiveSeconds / 60))} 分钟（累计{' '}
                {formatTimerMMSS(effectiveSeconds)}），将为你结算{' '}
                {formatDistance(sessionMeters)} 行程并保存断点。
              </p>
              <div className="grid grid-cols-2 gap-2.5 pt-1">
                <button
                  type="button"
                  onClick={() => setShowEndConfirm(false)}
                  className="h-11 rounded-xl border border-[var(--hairline)] text-xs font-medium"
                >
                  继续专注
                </button>
                <button
                  type="button"
                  onClick={() => handleFinishSession(false)}
                  className="h-11 rounded-xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium"
                >
                  确认结算
                </button>
              </div>
            </div>
          </div>
        )}

        {/* More Menu with Slide-to-Abandon */}
        {showMoreMenu && (
          <div
            className="absolute inset-0 z-40 bg-black/65 backdrop-blur-sm flex items-end justify-center"
            onClick={() => {
              setShowMoreMenu(false);
              setAbandonSlide(0);
            }}
          >
            <div
              onClick={(e) => e.stopPropagation()}
              className="w-full rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-surface)] p-5 pb-8 space-y-5"
            >
              <div className="w-10 h-1 rounded-full bg-[var(--hairline)] mx-auto" />
              <div className="space-y-1.5">
                <h3 className="font-serif-editorial text-lg font-semibold">中途放弃本次旅程</h3>
                <p className="text-xs text-[var(--ink-muted)] leading-relaxed">
                  不必苛责自己：已走里程会完整保留在断点处，随时可以回来继续。
                </p>
              </div>

              <div className="space-y-2">
                <div className="flex items-center justify-between text-[11px] text-[var(--ink-muted)]">
                  <span>向右滑动到底以确认放弃</span>
                  <span className="font-mono-tabular">{abandonSlide}%</span>
                </div>
                <input
                  type="range"
                  min={0}
                  max={100}
                  value={abandonSlide}
                  onChange={(e) => {
                    const val = Number(e.target.value);
                    setAbandonSlide(val);
                    if (val >= 96) {
                      setShowMoreMenu(false);
                      handleFinishSession(true);
                    }
                  }}
                  aria-label="滑动确认放弃旅程"
                  className="w-full accent-[var(--ink-primary)]"
                />
              </div>

              <button
                type="button"
                onClick={() => {
                  setShowMoreMenu(false);
                  setAbandonSlide(0);
                }}
                className="w-full h-11 rounded-xl border border-[var(--hairline)] text-xs font-medium"
              >
                返回专注
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
