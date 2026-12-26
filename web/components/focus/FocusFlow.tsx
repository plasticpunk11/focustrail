'use client';

import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { useRouter } from 'next/navigation';
import { Ico } from '@/lib/icons';
import { getAmbientEngine } from '@/lib/audio-engine';
import { formatTimer, formatDistance } from '@/lib/format';
import { track } from '@/lib/analytics';
import {
  AMBIENT_CHANNELS,
  DEFAULT_CONFIG,
  DURATION_PRESETS,
  FOCUS_TAGS,
  TIMER_MODE_META,
  METERS_PER_MINUTE,
  COUNTUP_LIMIT_MINUTES,
  emptyMix,
  modeSummary,
  pomodoroBreakMinutes,
  type AmbientMix,
  type DepartureConfig,
  type TerrainPreset,
  type TimerMode,
} from '@/lib/focus-protocol';
import type { Landmark } from '@/lib/types';
import {
  addTotalMeters,
  appendHistory,
  clearDraft,
  loadDraft,
  markRouteCompleted,
  routeProgress,
  saveDraft,
  saveResult,
  saveRouteProgress,
  type FocusDraft,
  type FocusResult,
  type MilestoneHit,
} from '@/lib/focus-store';
import Focus3DMap, { type MapStatus } from './Focus3DMap';

export type FocusMeta = {
  id: string;
  name: string;
  region: string;
  distanceKm: number;
  tagDefault?: string;
  milestones: { name: string; km: number; note?: string; isFinish?: boolean }[];
  landmarks: Landmark[];
  presets: TerrainPreset[];
};

const SPEED_OPTIONS: (1 | 60)[] = [1, 60];

export default function FocusFlow({ meta }: { meta: FocusMeta }) {
  const [stage, setStage] = useState<'config' | 'session'>('config');
  const [config, setConfig] = useState<DepartureConfig>(DEFAULT_CONFIG);
  const [tagName, setTagName] = useState(FOCUS_TAGS[0].name);
  const [resume, setResume] = useState<FocusDraft | null>(null);
  const [draft, setDraftState] = useState<FocusDraft | null>(null);

  useEffect(() => {
    const d = loadDraft();
    if (d && d.routeId === meta.id && d.effectiveSeconds > 0) setDraftState(d);
  }, [meta.id]);

  function start(cfg: DepartureConfig, tag: string, resumeDraft?: FocusDraft | null) {
    setConfig(cfg);
    setTagName(tag);
    setResume(resumeDraft ?? null);
    setStage('session');
  }

  if (stage === 'config') {
    return <ConfigView meta={meta} draft={draft} onStart={start} />;
  }
  return (
    <FocusSession
      meta={meta}
      config={config}
      tagName={tagName}
      resume={resume}
      onBack={() => setStage('config')}
    />
  );
}

/* ============================ 出发配置 ============================ */

function ConfigView({
  meta,
  draft,
  onStart,
}: {
  meta: FocusMeta;
  draft: FocusDraft | null;
  onStart: (cfg: DepartureConfig, tag: string, resume?: FocusDraft | null) => void;
}) {
  const [mode, setMode] = useState<TimerMode>(DEFAULT_CONFIG.mode);
  const [duration, setDuration] = useState(DEFAULT_CONFIG.durationMinutes);
  const [pomoPeriod, setPomoPeriod] = useState(25);
  const [tagId, setTagId] = useState(draft?.config.tagId ?? 'tag-work');
  const [customTags, setCustomTags] = useState<{ id: string; name: string }[]>([]);
  const [adding, setAdding] = useState(false);
  const [newTag, setNewTag] = useState('');
  const [sync, setSync] = useState(true);
  const tags = [...FOCUS_TAGS, ...customTags];
  const tagName = tags.find((t) => t.id === tagId)?.name ?? '深度工作';

  function addTag() {
    const name = newTag.trim();
    if (!name) return;
    const id = `tag-custom-${Date.now()}`;
    setCustomTags((prev) => [...prev, { id, name }]);
    setTagId(id);
    setNewTag('');
    setAdding(false);
  }

  function launch() {
    // 只上报是否带标签，不上报用户自由输入的标签文本（B11c 埋点脱敏）。
    track('focus_start', { routeId: meta.id, mode, hasTag: tagName.trim().length > 0 });
    onStart(
      {
        mode,
        durationMinutes: duration,
        tagId,
        focusModeSync: sync,
        speed: 1,
        pomodoroPeriod: pomoPeriod,
      },
      tagName,
    );
  }

  return (
    <div className="cfg">
      <div className="cfg-head">
        <div className="cfg-rg">{meta.region}</div>
        <h1>{meta.name}</h1>
        <div className="cfg-sub">
          全程 {meta.distanceKm} km · 每专注 1 分钟前进 {METERS_PER_MINUTE} 米
        </div>
      </div>

      {draft && (
        <button
          type="button"
          className="cfg-resume"
          onClick={() => onStart(draft.config, draft.tagName, draft)}
        >
          <Ico name="playCircle" size={18} />
          <span>
            继续上次专注 · 已专注 {formatTimer(draft.effectiveSeconds)}
            <i>从断点处接着走</i>
          </span>
          <Ico name="arrowRight" size={16} />
        </button>
      )}

      <div className="cfg-group">
        <div className="cfg-label">计时模式</div>
        <div className="cfg-modes">
          {TIMER_MODE_META.map((m) => (
            <button
              key={m.key}
              type="button"
              className={`cfg-mode ${mode === m.key ? 'on' : ''}`}
              onClick={() => setMode(m.key)}
            >
              <b>{m.label}</b>
              <span>{m.hint}</span>
            </button>
          ))}
        </div>
      </div>

      {mode === 'countdown' && (
        <div className="cfg-group">
          <div className="cfg-label">
            目标时长 <b className="cfg-dur">{duration} 分钟</b>
          </div>
          <input
            className="cfg-range"
            type="range"
            min={5}
            max={180}
            step={5}
            value={duration}
            onChange={(e) => setDuration(Number(e.target.value))}
            aria-label="专注目标时长"
          />
          <div className="cfg-ticks">
            {DURATION_PRESETS.map((d) => (
              <button
                key={d}
                type="button"
                className={`cfg-tick ${duration === d ? 'on' : ''}`}
                onClick={() => setDuration(d)}
              >
                {d}
              </button>
            ))}
          </div>
          <div className="cfg-hint">
            换算里程约 {(duration * METERS_PER_MINUTE) / 1000} km
          </div>
        </div>
      )}

      {mode === 'pomodoro' && (
        <div className="cfg-group">
          <div className="cfg-label">番茄周期</div>
          <div className="cfg-opts">
            {[15, 25, 50].map((p) => (
              <button
                key={p}
                type="button"
                className={`opt ${pomoPeriod === p ? 'on' : ''}`}
                onClick={() => setPomoPeriod(p)}
              >
                行军 {p} · 歇脚 {pomodoroBreakMinutes(p)}
              </button>
            ))}
          </div>
          <div className="cfg-hint">每 4 轮进入一次 15 分钟长歇</div>
        </div>
      )}

      <div className="cfg-group">
        <div className="cfg-label">专注事务</div>
        <div className="cfg-tags">
          {tags.map((t) => (
            <button
              key={t.id}
              type="button"
              className={`opt ${tagId === t.id ? 'on' : ''}`}
              onClick={() => setTagId(t.id)}
            >
              {t.name}
            </button>
          ))}
          {!adding && (
            <button type="button" className="opt opt-ghost" onClick={() => setAdding(true)}>
              + 新标签
            </button>
          )}
        </div>
        {adding && (
          <div className="cfg-addtag">
            <input
              autoFocus
              value={newTag}
              maxLength={12}
              placeholder="标签名称"
              onChange={(e) => setNewTag(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === 'Enter') addTag();
              }}
            />
            <button type="button" className="btn btn-sm btn-primary" onClick={addTag}>
              添加
            </button>
          </div>
        )}
      </div>

      <label className="cfg-switch">
        <span>
          专注守护
          <i>离开页面超过 1 分钟自动暂停并记录</i>
        </span>
        <input type="checkbox" checked={sync} onChange={(e) => setSync(e.target.checked)} />
        <em />
      </label>

      <div className="cfg-cta">
        <button type="button" className="btn btn-primary" onClick={launch}>
          出发
          <Ico name="arrowRight" size={16} />
        </button>
      </div>
    </div>
  );
}

/* ============================ 专注会话 ============================ */

function FocusSession({
  meta,
  config,
  tagName,
  resume,
  onBack,
}: {
  meta: FocusMeta;
  config: DepartureConfig;
  tagName: string;
  resume: FocusDraft | null;
  onBack: () => void;
}) {
  const router = useRouter();
  const engine = useMemo(() => getAmbientEngine(), []);
  const totalMeters = meta.distanceKm * 1000;
  const prevWalked = useMemo(() => routeProgress(meta.id), [meta.id]);

  const effRef = useRef(resume?.effectiveSeconds ?? 0);
  const pauseRef = useRef(resume?.pauseSeconds ?? 0);
  const lastWallRef = useRef(Date.now());
  const pausedRef = useRef(false);
  const speedRef = useRef<1 | 60>(config.speed);
  const startedAtRef = useRef(resume?.startedAtMs ?? Date.now());
  const lastBucketRef = useRef(-1);
  const lastMilestoneRef = useRef(-1);
  const targetAcceptedRef = useRef(false);
  const finishedRef = useRef(false);
  const pomoRef = useRef({ phase: 'focus' as 'focus' | 'short' | 'long', phaseSec: 0, cycle: 0 });
  const hitsRef = useRef<MilestoneHit[]>([]);
  const targetReachedRef = useRef(false);

  const [tick, setTick] = useState(0);
  const [paused, setPaused] = useState(false);
  const [speed, setSpeed] = useState<1 | 60>(config.speed);
  const [showMixer, setShowMixer] = useState(false);
  const [mix, setMix] = useState<AmbientMix>(
    resume?.ambientMix ?? meta.presets[0]?.mix ?? emptyMix(),
  );
  const [toast, setToast] = useState('');
  const [notice, setNotice] = useState('');
  const [targetReached, setTargetReached] = useState(false);
  const [targetAccepted, setTargetAccepted] = useState(false);
  const [confirmEnd, setConfirmEnd] = useState(false);
  const [mapStatus, setMapStatus] = useState<MapStatus>('loading');
  const [hits, setHits] = useState<MilestoneHit[]>([]);
  const [muted, setMuted] = useState(false);

  void tick;

  const eff = effRef.current;
  const sessionMeters = (eff / 60) * METERS_PER_MINUTE;
  const newWalked = Math.min(totalMeters, prevWalked + sessionMeters);
  const progressPct = totalMeters > 0 ? (newWalked / totalMeters) * 100 : 0;
  const remainingMeters = Math.max(0, totalMeters - (prevWalked + sessionMeters));

  const pomo = pomoRef.current;
  const pomoPhaseLabel =
    pomo.phase === 'long' ? '长歇' : pomo.phase === 'short' ? '歇脚' : '行军';
  const pomoRound =
    pomo.phase === 'focus' ? pomo.cycle + 1 : Math.max(1, pomo.cycle);

  const modeCopy =
    config.mode === 'countdown'
      ? targetReached
        ? '心流加班中'
        : `目标 ${config.durationMinutes} 分钟`
      : modeSummary(config.mode, config, {
          round: pomoRound,
          cycles: 4,
          phaseLabel: pomoPhaseLabel,
        });

  const doFinish = useCallback(
    (abandoned: boolean) => {
      if (finishedRef.current) return;
      finishedRef.current = true;
      const meters = (effRef.current / 60) * METERS_PER_MINUTE;
      const prev = routeProgress(meta.id);
      const next = Math.min(totalMeters, prev + meters);
      const overflow = Math.max(0, prev + meters - totalMeters);
      const justFinished = next >= totalMeters - 0.01;
      saveRouteProgress(meta.id, next);
      if (justFinished) markRouteCompleted(meta.id);
      addTotalMeters(meters);
      appendHistory({
        routeId: meta.id,
        endedAtMs: Date.now(),
        effectiveSeconds: Math.round(effRef.current),
      });
      const result: FocusResult = {
        routeId: meta.id,
        routeName: meta.name,
        region: meta.region,
        distanceKm: meta.distanceKm,
        tagName,
        mode: config.mode,
        startedAtMs: startedAtRef.current,
        endedAtMs: Date.now(),
        effectiveSeconds: Math.round(effRef.current),
        pauseSeconds: Math.round(pauseRef.current),
        sessionMeters: meters,
        prevWalkedMeters: prev,
        newWalkedMeters: next,
        justFinished,
        overflowMeters: overflow,
        milestonesHit: hitsRef.current,
        abandoned,
        speed: speedRef.current,
      };
      saveResult(result);
      clearDraft();
      engine.stop();
      track('focus_complete', {
        routeId: meta.id,
        effectiveSeconds: result.effectiveSeconds,
        justFinished,
        abandoned,
      });
      router.push('/app/settlement/');
    },
    [engine, meta, router, tagName, totalMeters, config.mode],
  );

  useEffect(() => {
    engine.unlock().then(() => engine.setMix(mix));
    return () => {
      engine.stop();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    if (!resume) return;
    const current = prevWalked + (effRef.current / 60) * METERS_PER_MINUTE;
    for (let i = 1; i < meta.milestones.length; i += 1) {
      if (current >= meta.milestones[i].km * 1000) lastMilestoneRef.current = i;
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    engine.setMix(muted ? emptyMix() : mix);
  }, [mix, muted, engine]);

  useEffect(() => {
    const interval = window.setInterval(
      () => {
        if (finishedRef.current) return;
        const now = Date.now();
        let delta = (now - lastWallRef.current) / 1000;
        lastWallRef.current = now;
        if (delta < 0) delta = 0;
        if (pausedRef.current) {
          pauseRef.current += delta;
          setTick((n) => n + 1);
          return;
        }
        if (delta > 120) delta = 0;
        const scaled = delta * speedRef.current;
        if (config.mode === 'pomodoro') {
          advancePomodoro(scaled);
        } else {
          effRef.current += scaled;
        }
        checkProgress();
        setTick((n) => n + 1);
      },
      speedRef.current === 60 ? 250 : 500,
    );
    return () => window.clearInterval(interval);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [config.mode, speed]);

  function advancePomodoro(seconds: number) {
    const p = pomoRef.current;
    let remaining = seconds;
    let guard = 0;
    while (remaining > 0 && guard < 2000) {
      guard += 1;
      if (p.phase === 'focus') {
        const total = config.pomodoroPeriod * 60;
        const space = total - p.phaseSec;
        const used = Math.min(remaining, space);
        p.phaseSec += used;
        effRef.current += used;
        remaining -= used;
        if (p.phaseSec >= total - 1e-6) {
          p.cycle += 1;
          p.phase = p.cycle % 4 === 0 ? 'long' : 'short';
          p.phaseSec = 0;
        }
      } else {
        const total = p.phase === 'long' ? 15 * 60 : pomodoroBreakMinutes(config.pomodoroPeriod) * 60;
        const space = total - p.phaseSec;
        const used = Math.min(remaining, space);
        p.phaseSec += used;
        remaining -= used;
        if (p.phaseSec >= total - 1e-6) {
          p.phase = 'focus';
          p.phaseSec = 0;
        }
      }
    }
  }

  function checkProgress() {
    const meters = (effRef.current / 60) * METERS_PER_MINUTE;
    const current = Math.min(totalMeters, prevWalked + meters);
    for (let i = 1; i < meta.milestones.length; i += 1) {
      const threshold = meta.milestones[i].km * 1000;
      if (i > lastMilestoneRef.current && current >= threshold) {
        lastMilestoneRef.current = i;
        const m = meta.milestones[i];
        hitsRef.current = [...hitsRef.current, { name: m.name, km: m.km, note: m.note }];
        setHits(hitsRef.current);
        setToast(`已抵达里程碑「${m.name}」`);
        void engine.chime('milestone');
        window.setTimeout(() => setToast(''), 4200);
      }
    }
    if (config.mode === 'countdown' && !targetReachedRef.current && effRef.current >= config.durationMinutes * 60) {
      targetReachedRef.current = true;
      setTargetReached(true);
      void engine.chime('completion');
    }
    if (config.mode === 'countup' && effRef.current >= COUNTUP_LIMIT_MINUTES * 60) {
      doFinish(false);
    }
    if (prevWalked + meters >= totalMeters - 0.01) {
      doFinish(false);
    }
    const bucket = Math.floor(effRef.current / 5);
    if (bucket > lastBucketRef.current) {
      lastBucketRef.current = bucket;
      saveDraft({
        routeId: meta.id,
        config,
        effectiveSeconds: effRef.current,
        pauseSeconds: pauseRef.current,
        startedAtMs: startedAtRef.current,
        savedAtMs: Date.now(),
        ambientMix: mix,
        tagName,
      });
    }
  }

  function togglePause() {
    if (finishedRef.current) return;
    const now = Date.now();
    if (pausedRef.current) {
      pausedRef.current = false;
      setPaused(false);
      lastWallRef.current = now;
      setNotice('');
    } else {
      pausedRef.current = true;
      setPaused(true);
      setConfirmEnd(false);
    }
  }

  function toggleSpeed() {
    if (finishedRef.current) return;
    const next: 1 | 60 = speedRef.current === 1 ? 60 : 1;
    speedRef.current = next;
    setSpeed(next);
  }

  useEffect(() => {
    function onVis() {
      if (document.hidden) return;
      if (finishedRef.current) return;
      const now = Date.now();
      const away = (now - lastWallRef.current) / 1000;
      if (config.focusModeSync && away > 60 && !pausedRef.current) {
        pausedRef.current = true;
        setPaused(true);
        setNotice(`刚刚离开页面 ${Math.round(away)} 秒，已温和暂停，点击继续前行`);
      }
      lastWallRef.current = now;
    }
    document.addEventListener('visibilitychange', onVis);
    return () => document.removeEventListener('visibilitychange', onVis);
  }, [config.focusModeSync]);

  const displaySeconds =
    config.mode === 'countdown'
      ? targetReached
        ? effRef.current - config.durationMinutes * 60
        : Math.max(0, config.durationMinutes * 60 - effRef.current)
      : effRef.current;

  return (
    <div className="focus">
      <Focus3DMap
        routeId={meta.id}
        landmarks={meta.landmarks}
        walkedMeters={newWalked}
        pitch={55}
        onStatus={setMapStatus}
      />

      <div className="focus-top">
        <button type="button" className="app-bar-btn" onClick={() => setConfirmEnd(true)} aria-label="退出专注">
          <Ico name="back" size={18} />
        </button>
        <div className="focus-top-name">
          <b>{meta.name}</b>
          <span>{tagName} · {modeCopy}</span>
        </div>
        <button
          type="button"
          className={`focus-speed ${speed === 60 ? 'on' : ''}`}
          onClick={toggleSpeed}
          aria-label="切换演示倍速"
        >
          {speed}×
        </button>
        <button type="button" className="app-bar-btn" onClick={() => setShowMixer(true)} aria-label="环境音混音">
          <Ico name="volume" size={17} />
        </button>
      </div>

      {toast && <div className="focus-toast">{toast}</div>}

      {mapStatus === 'ready' && (
        <div className="focus-sensory">
          <span>{progressPct.toFixed(0)}%</span>
          <i>·</i>
          <span>剩余 {formatDistance(remainingMeters)}</span>
        </div>
      )}

      {paused && (
        <div className="focus-pause">
          <Ico name="pause" size={26} />
          <b>已暂停行进</b>
          <span>旅者正在原地休整，点击继续按钮恢复</span>
        </div>
      )}

      <div className="focus-card">
        <div className="focus-timer">
          <span className="mono">
            {config.mode === 'countdown' && targetReached ? '+' : ''}
            {formatTimer(displaySeconds)}
          </span>
          <span className="focus-mode">{modeCopy}</span>
        </div>
        <div className="focus-bar">
          <i style={{ width: `${Math.min(100, progressPct)}%` }} />
        </div>
        <div className="focus-line">
          已走 +{formatDistance(sessionMeters)} · 已行 {progressPct.toFixed(0)}% · 剩余{' '}
          {formatDistance(remainingMeters)}
        </div>
        <div className="focus-actions">
          <button type="button" className="btn btn-soft" onClick={togglePause}>
            <Ico name={paused ? 'play' : 'pause'} size={16} />
            {paused ? '继续行进' : '暂停'}
          </button>
          <button type="button" className="btn btn-primary" onClick={() => setConfirmEnd(true)}>
            <Ico name="stop" size={16} />
            结束专注
          </button>
        </div>
      </div>

      {notice && (
        <div className="focus-notice" onClick={() => setNotice('')}>
          {notice}
        </div>
      )}

      {targetReached && !targetAccepted && (
        <div className="focus-target">
          <b>已达成 {config.durationMinutes} 分钟目标！</b>
          <span>旅者仍在山路上等待你的决定：现在扎营结算，或继续心流加班积累更多里程。</span>
          <div>
            <button
              type="button"
              className="btn btn-ghost btn-sm"
              onClick={() => {
                setTargetAccepted(true);
              }}
            >
              继续心流前行
            </button>
            <button type="button" className="btn btn-primary btn-sm" onClick={() => doFinish(false)}>
              扎营并结算
            </button>
          </div>
        </div>
      )}

      {confirmEnd && (
        <div className="focus-modal-scrim" onClick={() => setConfirmEnd(false)}>
          <div className="focus-modal" onClick={(e) => e.stopPropagation()}>
            <b>本次先扎营休息？</b>
            <p>
              本次「{tagName}」有效专注 {Math.round(effRef.current / 60)} 分钟（累计{' '}
              {formatTimer(effRef.current)}），将为你结算 {formatDistance(sessionMeters)} 行程并保存断点。
            </p>
            <div className="focus-modal-actions">
              <button type="button" className="btn btn-ghost btn-sm" onClick={() => setConfirmEnd(false)}>
                继续专注
              </button>
              <button type="button" className="btn btn-primary btn-sm" onClick={() => doFinish(true)}>
                确认扎营
              </button>
            </div>
          </div>
        </div>
      )}

      {showMixer && (
        <Mixer
          presets={meta.presets}
          mix={mix}
          muted={muted}
          onChange={setMix}
          onMute={() => setMuted((m) => !m)}
          onClose={() => setShowMixer(false)}
        />
      )}
    </div>
  );
}

/* ============================ 混音台 ============================ */

function Mixer({
  presets,
  mix,
  muted,
  onChange,
  onMute,
  onClose,
}: {
  presets: TerrainPreset[];
  mix: AmbientMix;
  muted: boolean;
  onChange: (mix: AmbientMix) => void;
  onMute: () => void;
  onClose: () => void;
}) {
  return (
    <div className="mixer-scrim" onClick={onClose}>
      <div className="mixer" onClick={(e) => e.stopPropagation()}>
        <div className="mixer-head">
          <b>环境音混音台</b>
          <div>
            <button type="button" className="mixer-mute" onClick={onMute}>
              {muted ? '取消静音' : '全部静音'}
            </button>
            <button type="button" className="btn btn-sm btn-primary" onClick={onClose}>
              完成
            </button>
          </div>
        </div>
        <div className="mixer-presets">
          {presets.map((p) => (
            <button
              key={p.id}
              type="button"
              className="opt"
              onClick={() => onChange(p.mix)}
            >
              {p.label}
            </button>
          ))}
        </div>
        <div className="mixer-rows">
          {AMBIENT_CHANNELS.map((c) => (
            <div className="mixer-row" key={c.key}>
              <span className="mixer-ico">
                <Ico name={c.icon} size={15} />
              </span>
              <span className="mixer-label">{c.label}</span>
              <input
                type="range"
                min={0}
                max={100}
                value={Math.round((mix[c.key] || 0) * 100)}
                onChange={(e) =>
                  onChange({ ...mix, [c.key]: Number(e.target.value) / 100 })
                }
                aria-label={`${c.label} 音量`}
              />
              <span className="mixer-pct">{Math.round((mix[c.key] || 0) * 100)}%</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}