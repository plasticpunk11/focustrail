import React, { useEffect, useMemo, useState } from 'react';
import {
  ArrowLeft,
  CloudRain,
  Flame,
  Plus,
  Tag,
  Timer,
  Volume2,
  Waves,
  Wind,
  X,
  Zap,
} from 'lucide-react';
import { ROUTES } from '../data/routes';
import { useAppStore } from '../store/useAppStore';
import {
  AmbientMixLevels,
  AmbientSoundChannel,
  ConvertRate,
  TimerMode,
} from '../types/focustrail';
import { ambientAudio, DEFAULT_AMBIENT_MIX } from '../utils/ambientAudio';
import { formatDistance } from '../utils/geo';

const PRESET_DURATIONS = [25, 45, 60, 90, 120];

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

export const DepartureConfigSheet: React.FC = () => {
  const {
    state,
    configRouteId,
    openDepartureConfig,
    startFocusSession,
    updateSettings,
    addFocusTag,
    deleteFocusTag,
    setLastDeparturePrefs,
  } = useAppStore();

  const [timerMode, setTimerMode] = useState<TimerMode>(state.lastTimerMode || 'countdown');
  const [tagId, setTagId] = useState<string>(
    state.lastTagId || state.focusTags[0]?.id || 'tag-work'
  );
  const [addingTag, setAddingTag] = useState(false);
  const [newTagName, setNewTagName] = useState('');

  const [durationMinutes, setDurationMinutes] = useState(25);
  const [convertRate, setConvertRate] = useState<ConvertRate>(state.settings.convertRate);
  const [ambientMix, setAmbientMix] = useState<AmbientMixLevels>({ ...DEFAULT_AMBIENT_MIX });
  const [focusModeSync, setFocusModeSync] = useState(state.settings.focusModeSync);
  const [demoSpeedMultiplier, setDemoSpeedMultiplier] = useState<1 | 60>(1);
  const [countdown, setCountdown] = useState<number | null>(null);

  const route = useMemo(
    () => ROUTES.find((r) => r.id === configRouteId) ?? null,
    [configRouteId]
  );

  const currentTrek = useMemo(
    () =>
      route
        ? state.treks.find((t) => t.routeId === route.id && t.status !== 'finished') ?? null
        : null,
    [route, state.treks]
  );

  const primaryAmbientChannel = useMemo(() => {
    const active = SOUND_CHANNELS.find((c) => ambientMix[c.key] > 0.05);
    return active ? active.key : 'none';
  }, [ambientMix]);

  useEffect(() => {
    if (countdown === null || !route) return;
    if (countdown <= 0) {
      setLastDeparturePrefs(tagId, timerMode);
      startFocusSession(route.id, {
        durationMinutes: timerMode === 'countup' ? 240 : durationMinutes,
        timerMode,
        tagId,
        convertRate,
        ambientSound: primaryAmbientChannel,
        ambientMix,
        focusModeSync,
        demoSpeedMultiplier,
      });
      setCountdown(null);
      return;
    }
    const t = setTimeout(() => setCountdown((c) => (c !== null ? c - 1 : null)), 700);
    return () => clearTimeout(t);
  }, [
    countdown,
    route,
    durationMinutes,
    timerMode,
    tagId,
    convertRate,
    primaryAmbientChannel,
    ambientMix,
    focusModeSync,
    demoSpeedMultiplier,
    startFocusSession,
    setLastDeparturePrefs,
  ]);

  if (!route) return null;

  const walkedMeters = currentTrek?.walkedMeters ?? 0;
  const projectedMeters =
    timerMode === 'countdown' ? durationMinutes * convertRate : 60 * convertRate;
  const projectedTotalMeters = Math.min(route.distanceKm * 1000, walkedMeters + projectedMeters);

  const targetMilestone = route.milestones.find(
    (m) => m.km * 1000 > walkedMeters + 1 && m.km * 1000 <= projectedTotalMeters + 1
  );
  const nextMilestone = route.milestones.find((m) => m.km * 1000 > walkedMeters + 1);

  const toggleSoundChannel = (ch: AmbientSoundChannel) => {
    const next: AmbientMixLevels = {
      ...ambientMix,
      [ch]: ambientMix[ch] > 0.05 ? 0 : 0.75,
    };
    setAmbientMix(next);
    ambientAudio.setMix(next);
  };

  const setChannelLevel = (ch: AmbientSoundChannel, level: number) => {
    const next: AmbientMixLevels = { ...ambientMix, [ch]: level };
    setAmbientMix(next);
    ambientAudio.setMix(next);
  };

  const handleCreateTag = () => {
    const clean = newTagName.trim();
    if (!clean) return;
    const created = addFocusTag(clean);
    setTagId(created.id);
    setNewTagName('');
    setAddingTag(false);
  };

  const activeChannels = SOUND_CHANNELS.filter((c) => ambientMix[c.key] > 0.05);

  return (
    <div className="fixed inset-0 z-50 flex justify-center bg-[var(--bg-canvas)]">
      <div className="relative w-full max-w-[430px] h-[100dvh] flex flex-col bg-[var(--bg-canvas)] overflow-hidden">
        {/* Top Bar */}
        <header className="shrink-0 h-14 px-4 flex items-center justify-between border-b border-[var(--hairline)]">
          <button
            type="button"
            onClick={() => {
              ambientAudio.stop();
              openDepartureConfig(null);
            }}
            aria-label="返回"
            className="w-10 h-10 -ml-1 rounded-full flex items-center justify-center hover:bg-[var(--bg-elevated)]"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <span className="text-sm font-medium">出发配置</span>
          <div className="w-10" />
        </header>

        {/* Scrollable Config Body */}
        <div className="flex-1 overflow-y-auto p-5 pb-28 space-y-6">
          {/* Selected Route Recap */}
          <div className="space-y-1">
            <p className="text-[11px] text-[var(--ink-muted)]">{route.region}</p>
            <h1 className="font-serif-editorial text-2xl font-semibold">{route.name}</h1>
          </div>

          {/* 1. Focus Tag Selector */}
          <section className="space-y-2.5">
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium text-[var(--ink-secondary)] flex items-center gap-1.5">
                <Tag className="w-3.5 h-3.5" />
                <span>专注事务标签</span>
              </span>
              <button
                type="button"
                onClick={() => setAddingTag((v) => !v)}
                className="text-[11px] text-[var(--ink-muted)] hover:text-[var(--ink-primary)] flex items-center gap-1 min-h-[32px]"
              >
                <Plus className="w-3 h-3" />
                <span>{addingTag ? '取消' : '新建标签'}</span>
              </button>
            </div>

            {addingTag && (
              <div className="flex items-center gap-2">
                <input
                  type="text"
                  value={newTagName}
                  onChange={(e) => setNewTagName(e.target.value)}
                  onKeyDown={(e) => e.key === 'Enter' && handleCreateTag()}
                  maxLength={10}
                  placeholder="输入标签名（如：论文修改）"
                  className="flex-1 h-10 px-3 rounded-xl border border-[var(--hairline)] bg-[var(--bg-surface)] text-xs focus:outline-none"
                />
                <button
                  type="button"
                  onClick={handleCreateTag}
                  className="h-10 px-3.5 rounded-xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium shrink-0"
                >
                  添加
                </button>
              </div>
            )}

            <div className="flex items-center gap-2 flex-wrap">
              {state.focusTags.map((tag) => {
                const isSelected = tagId === tag.id;
                return (
                  <div key={tag.id} className="inline-flex items-center">
                    <button
                      type="button"
                      onClick={() => setTagId(tag.id)}
                      className={`min-h-[38px] px-3 rounded-xl border text-xs font-medium transition-colors flex items-center gap-1.5 ${
                        isSelected
                          ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                          : 'border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]'
                      }`}
                    >
                      <span>{tag.name}</span>
                      {tag.isCustom && (
                        <span
                          role="button"
                          tabIndex={0}
                          aria-label={`删除 ${tag.name}`}
                          onClick={(e) => {
                            e.stopPropagation();
                            deleteFocusTag(tag.id);
                            if (tagId === tag.id) {
                              setTagId(state.focusTags[0]?.id ?? 'tag-work');
                            }
                          }}
                          onKeyDown={(e) => {
                            if (e.key === 'Enter') {
                              e.stopPropagation();
                              deleteFocusTag(tag.id);
                            }
                          }}
                          className="opacity-65 hover:opacity-100 ml-0.5"
                        >
                          <X className="w-3 h-3" />
                        </span>
                      )}
                    </button>
                  </div>
                );
              })}
            </div>
          </section>

          {/* 2. Timer Mode & Duration */}
          <section className="space-y-3">
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium text-[var(--ink-secondary)] flex items-center gap-1.5">
                <Timer className="w-3.5 h-3.5" />
                <span>计时模式</span>
              </span>
              {timerMode === 'countdown' && (
                <span className="font-mono-tabular text-sm font-semibold">{durationMinutes} 分钟</span>
              )}
            </div>

            <div className="grid grid-cols-2 gap-1 p-1 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]">
              <button
                type="button"
                onClick={() => setTimerMode('countdown')}
                className={`min-h-[40px] rounded-xl text-xs font-medium transition-colors ${
                  timerMode === 'countdown'
                    ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                    : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
                }`}
              >
                倒计时（目标冲刺）
              </button>
              <button
                type="button"
                onClick={() => setTimerMode('countup')}
                className={`min-h-[40px] rounded-xl text-xs font-medium transition-colors ${
                  timerMode === 'countup'
                    ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                    : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
                }`}
              >
                正计时（自由心流）
              </button>
            </div>

            {timerMode === 'countdown' ? (
              <>
                <div className="grid grid-cols-5 gap-2">
                  {PRESET_DURATIONS.map((m) => (
                    <button
                      key={m}
                      type="button"
                      onClick={() => setDurationMinutes(m)}
                      className={`h-11 rounded-xl border text-xs font-mono-tabular font-medium transition-colors ${
                        durationMinutes === m
                          ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                          : 'border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]'
                      }`}
                    >
                      {m}m
                    </button>
                  ))}
                </div>
                <input
                  type="range"
                  min={5}
                  max={240}
                  step={5}
                  value={durationMinutes}
                  onChange={(e) => setDurationMinutes(Number(e.target.value))}
                  aria-label="自定义专注分钟数"
                  className="w-full accent-[var(--ink-primary)]"
                />
              </>
            ) : (
              <p className="text-xs text-[var(--ink-muted)] leading-relaxed rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-4 py-3">
                从 00:00 开始自由向上计时（单次上限 240 分钟），不被倒计时闹钟打断心流，随时点击「结束专注」按实际时长结算里程。
              </p>
            )}
          </section>

          {/* 3. Convert Rate */}
          <section className="space-y-2.5">
            <span className="text-xs font-medium text-[var(--ink-secondary)]">行进换算档位</span>
            <div className="grid grid-cols-3 gap-2">
              {[
                { rate: 50 as ConvertRate, label: '慢速', desc: '50m / 分' },
                { rate: 100 as ConvertRate, label: '标准', desc: '100m / 分' },
                { rate: 200 as ConvertRate, label: '挑战', desc: '200m / 分' },
              ].map((opt) => (
                <button
                  key={opt.rate}
                  type="button"
                  onClick={() => {
                    setConvertRate(opt.rate);
                    updateSettings({ convertRate: opt.rate });
                  }}
                  className={`p-3 rounded-2xl border text-left transition-colors ${
                    convertRate === opt.rate
                      ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                      : 'border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-primary)]'
                  }`}
                >
                  <p className="text-xs font-semibold">{opt.label}</p>
                  <p
                    className={`text-[11px] font-mono-tabular mt-0.5 ${
                      convertRate === opt.rate ? 'opacity-80' : 'text-[var(--ink-muted)]'
                    }`}
                  >
                    {opt.desc}
                  </p>
                </button>
              ))}
            </div>
          </section>

          {/* Projected Distance & Milestone Box */}
          <section className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-2">
            <div className="flex items-center justify-between text-xs">
              <span className="text-[var(--ink-muted)]">
                {timerMode === 'countdown' ? '本次预计行进' : '每 60 分钟预计行进'}
              </span>
              <span className="font-mono-tabular text-base font-semibold">
                {formatDistance(projectedMeters)}
              </span>
            </div>
            <p className="text-xs text-[var(--ink-secondary)]">
              {timerMode === 'countdown'
                ? targetMilestone
                  ? `预计本程可抵达里程碑「${targetMilestone.name}」并触发沿途奇遇`
                  : nextMilestone
                  ? `距下一地标「${nextMilestone.name}」还差 ${formatDistance(
                      Math.max(0, nextMilestone.km * 1000 - walkedMeters)
                    )}`
                  : '本程将直接冲刺终点'
                : nextMilestone
                ? `距下一奇遇地标「${nextMilestone.name}」还差 ${formatDistance(
                    Math.max(0, nextMilestone.km * 1000 - walkedMeters)
                  )}`
                : '冲刺最后路段，即将抵达终点'}
            </p>
          </section>

          {/* 4. Multi-Track Ambient Sound Mixer */}
          <section className="space-y-2.5">
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium text-[var(--ink-secondary)] flex items-center gap-1.5">
                <Volume2 className="w-3.5 h-3.5" />
                <span>多轨白噪音混音</span>
              </span>
              <span className="text-[11px] text-[var(--ink-muted)]">
                {activeChannels.length > 0 ? `已开启 ${activeChannels.length} 轨` : '可叠加试听'}
              </span>
            </div>

            <div className="grid grid-cols-4 gap-2">
              {SOUND_CHANNELS.map(({ key, label, Icon }) => {
                const active = ambientMix[key] > 0.05;
                return (
                  <button
                    key={key}
                    type="button"
                    onClick={() => toggleSoundChannel(key)}
                    className={`h-11 rounded-xl border flex items-center justify-center gap-1.5 text-xs font-medium transition-colors ${
                      active
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                        : 'border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]'
                    }`}
                  >
                    <Icon className="w-3.5 h-3.5" />
                    <span>{label}</span>
                  </button>
                );
              })}
            </div>

            {activeChannels.length > 0 && (
              <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] px-4 py-3 space-y-2.5">
                {activeChannels.map(({ key, label }) => (
                  <div key={key} className="flex items-center gap-3 text-xs">
                    <span className="w-9 text-[var(--ink-secondary)] shrink-0">{label}</span>
                    <input
                      type="range"
                      min={0.1}
                      max={1}
                      step={0.05}
                      value={ambientMix[key]}
                      onChange={(e) => setChannelLevel(key, Number(e.target.value))}
                      aria-label={`${label}音量`}
                      className="flex-1 accent-[var(--ink-primary)]"
                    />
                    <span className="w-9 text-right font-mono-tabular text-[11px] text-[var(--ink-muted)]">
                      {Math.round(ambientMix[key] * 100)}%
                    </span>
                  </div>
                ))}
              </div>
            )}
          </section>

          {/* 5. Anti-Distraction & Demo Speed */}
          <section className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] divide-y divide-[var(--hairline)] px-4">
            <div className="py-3.5 flex items-center justify-between">
              <div>
                <p className="text-xs font-medium">专注防分心监测</p>
                <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
                  切出超过 {state.settings.graceSeconds || '关闭'} 秒将温和暂停计时
                </p>
              </div>
              <button
                type="button"
                role="switch"
                aria-checked={focusModeSync}
                onClick={() => setFocusModeSync((v) => !v)}
                className={`w-11 h-6 rounded-full p-0.5 transition-colors ${
                  focusModeSync ? 'bg-[var(--cta-bg)]' : 'bg-[var(--bg-elevated)]'
                }`}
              >
                <div
                  className={`w-5 h-5 rounded-full transition-transform ${
                    focusModeSync
                      ? 'translate-x-5 bg-[var(--cta-ink)]'
                      : 'translate-x-0 bg-[var(--ink-muted)]'
                  }`}
                />
              </button>
            </div>

            <div className="py-3.5 flex items-center justify-between">
              <div>
                <p className="text-xs font-medium flex items-center gap-1.5">
                  <Zap className="w-3.5 h-3.5" />
                  <span>Demo 行进倍速体验</span>
                </p>
                <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
                  开启 60× 后 1 秒等于 1 分钟，便于快速体验里程碑奇遇
                </p>
              </div>
              <div className="flex rounded-lg border border-[var(--hairline)] overflow-hidden text-[11px] font-mono-tabular">
                <button
                  type="button"
                  onClick={() => setDemoSpeedMultiplier(1)}
                  className={`px-2.5 py-1.5 ${
                    demoSpeedMultiplier === 1
                      ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                      : 'text-[var(--ink-muted)]'
                  }`}
                >
                  1×
                </button>
                <button
                  type="button"
                  onClick={() => setDemoSpeedMultiplier(60)}
                  className={`px-2.5 py-1.5 ${
                    demoSpeedMultiplier === 60
                      ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                      : 'text-[var(--ink-muted)]'
                  }`}
                >
                  60×
                </button>
              </div>
            </div>
          </section>
        </div>

        {/* Bottom Launch Button */}
        <div
          className="absolute bottom-0 left-0 right-0 p-4 pt-6 bg-gradient-to-t from-[var(--bg-canvas)] via-[var(--bg-canvas)] to-transparent"
          style={{ paddingBottom: 'max(16px, env(safe-area-inset-bottom))' }}
        >
          <button
            type="button"
            onClick={() => setCountdown(3)}
            className="w-full h-12 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] font-medium text-sm shadow-lg active:scale-[0.98] transition-transform"
          >
            出发
          </button>
        </div>

        {/* 3-Second Departure Countdown Overlay */}
        {countdown !== null && (
          <div className="absolute inset-0 z-40 bg-[#0a0a0b]/92 backdrop-blur-md flex flex-col items-center justify-center text-white space-y-4">
            <p className="text-xs tracking-[0.2em] text-white/60">准备踏上山路</p>
            <span className="font-mono-tabular text-7xl font-semibold">{countdown}</span>
            <p className="font-serif-editorial text-lg text-white/85">{route.name}</p>
          </div>
        )}
      </div>
    </div>
  );
};
