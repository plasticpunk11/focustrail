export type TimerMode = 'countdown' | 'countup' | 'pomodoro';

export const AMBIENT_CHANNELS = [
  { key: 'wind', label: '山风', icon: 'wind' },
  { key: 'stream', label: '溪流', icon: 'waves' },
  { key: 'campfire', label: '营火', icon: 'flame' },
  { key: 'rain', label: '细雨', icon: 'rain' },
  { key: 'birds', label: '鸟鸣', icon: 'bird' },
  { key: 'footsteps', label: '脚步', icon: 'footprints' },
  { key: 'leaves', label: '林叶', icon: 'leaf' },
  { key: 'snowwind', label: '风雪', icon: 'snow' },
  { key: 'crickets', label: '夜虫', icon: 'bug' },
] as const;

export type AmbientChannel = (typeof AMBIENT_CHANNELS)[number]['key'];
export type AmbientMix = Record<AmbientChannel, number>;

export function emptyMix(): AmbientMix {
  return {
    wind: 0,
    stream: 0,
    campfire: 0,
    rain: 0,
    birds: 0,
    footsteps: 0,
    leaves: 0,
    snowwind: 0,
    crickets: 0,
  };
}

export function mixTotal(mix: AmbientMix): number {
  return AMBIENT_CHANNELS.reduce((sum, c) => sum + (mix[c.key] || 0), 0);
}

export const METERS_PER_MINUTE = 100;
export const COUNTUP_LIMIT_MINUTES = 240;
export const DURATION_PRESETS = [15, 25, 45, 60, 90];
export const DEFAULT_DURATION = 45;

export const FOCUS_TAGS = [
  { id: 'tag-work', name: '深度工作' },
  { id: 'tag-study', name: '专注学习' },
  { id: 'tag-read', name: '阅读' },
  { id: 'tag-create', name: '创作' },
  { id: 'tag-rest', name: '静心' },
];

export const TIMER_MODE_META: { key: TimerMode; label: string; hint: string }[] = [
  { key: 'countdown', label: '倒计时', hint: '设定目标时长，走完自动结算' },
  { key: 'countup', label: '正计时', hint: '不设目标，自由心流，随时停下结束' },
  { key: 'pomodoro', label: '番茄', hint: '按固定节奏行军与歇脚，循环推进' },
];

export function pomodoroBreakMinutes(periodMinutes: number): number {
  if (periodMinutes === 15) return 3;
  if (periodMinutes === 50) return 10;
  return 5;
}

export type DepartureConfig = {
  mode: TimerMode;
  durationMinutes: number;
  tagId: string;
  focusModeSync: boolean;
  speed: 1 | 60;
  pomodoroPeriod: number;
};

export const DEFAULT_CONFIG: DepartureConfig = {
  mode: 'countdown',
  durationMinutes: DEFAULT_DURATION,
  tagId: 'tag-work',
  focusModeSync: true,
  speed: 1,
  pomodoroPeriod: 25,
};

export type TerrainPreset = {
  id: string;
  label: string;
  subtitle: string;
  mix: AmbientMix;
};

export function modeSummary(
  mode: TimerMode,
  config: DepartureConfig,
  pomo?: { round: number; cycles: number; phaseLabel: string } | null,
): string {
  if (mode === 'countdown') return `目标 ${config.durationMinutes} 分钟`;
  if (mode === 'countup') return '自由正计时';
  if (pomo) return `第 ${pomo.round}/${pomo.cycles} 轮 · ${pomo.phaseLabel}`;
  return '番茄节奏';
}

export function scaleMix(mix: AmbientMix, factor: number): AmbientMix {
  const out = emptyMix();
  for (const c of AMBIENT_CHANNELS) {
    out[c.key] = Math.min(1, Math.max(0, mix[c.key] * factor));
  }
  return out;
}