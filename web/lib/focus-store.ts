import type { AmbientMix, DepartureConfig, TimerMode } from './focus-protocol';

export const COMPLETED_KEY = 'ft.completedRoutes.v1';

const DRAFT_KEY = 'ft.focusDraft.v1';
const RESULT_KEY = 'ft.focusResult.v1';
const HISTORY_KEY = 'ft.focusHistory.v1';
const PROGRESS_KEY = 'ft.routeProgress.v1';
const TOTAL_KEY = 'ft.totalMeters.v1';

export type FocusDraft = {
  routeId: string;
  config: DepartureConfig;
  effectiveSeconds: number;
  pauseSeconds: number;
  startedAtMs: number;
  savedAtMs: number;
  ambientMix: AmbientMix;
  tagName: string;
};

export type MilestoneHit = { name: string; km: number; note?: string };

export type FocusResult = {
  routeId: string;
  routeName: string;
  region: string;
  distanceKm: number;
  tagName: string;
  mode: TimerMode;
  startedAtMs: number;
  endedAtMs: number;
  effectiveSeconds: number;
  pauseSeconds: number;
  sessionMeters: number;
  prevWalkedMeters: number;
  newWalkedMeters: number;
  justFinished: boolean;
  overflowMeters: number;
  milestonesHit: MilestoneHit[];
  abandoned: boolean;
  speed: number;
};

function read<T>(key: string, fallback: T): T {
  if (typeof window === 'undefined') return fallback;
  try {
    const raw = window.localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  } catch {
    return fallback;
  }
}

function write(key: string, value: unknown): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(key, JSON.stringify(value));
  } catch {
    /* storage unavailable */
  }
}

export function loadDraft(): FocusDraft | null {
  return read<FocusDraft | null>(DRAFT_KEY, null);
}

export function saveDraft(draft: FocusDraft): void {
  write(DRAFT_KEY, draft);
}

export function clearDraft(): void {
  if (typeof window !== 'undefined') window.localStorage.removeItem(DRAFT_KEY);
}

export function saveResult(result: FocusResult): void {
  write(RESULT_KEY, result);
}

export function loadResult(): FocusResult | null {
  return read<FocusResult | null>(RESULT_KEY, null);
}

export function clearResult(): void {
  if (typeof window !== 'undefined') window.localStorage.removeItem(RESULT_KEY);
}

export function routeProgress(routeId: string): number {
  const map = read<Record<string, number>>(PROGRESS_KEY, {});
  return map[routeId] ?? 0;
}

export function saveRouteProgress(routeId: string, meters: number): void {
  const map = read<Record<string, number>>(PROGRESS_KEY, {});
  map[routeId] = Math.max(0, meters);
  write(PROGRESS_KEY, map);
}

export type HistoryItem = {
  routeId: string;
  endedAtMs: number;
  effectiveSeconds: number;
};

export function appendHistory(item: HistoryItem): void {
  const list = read<HistoryItem[]>(HISTORY_KEY, []);
  list.push(item);
  if (list.length > 500) list.splice(0, list.length - 500);
  write(HISTORY_KEY, list);
}

export function todayMinutes(): number {
  const list = read<HistoryItem[]>(HISTORY_KEY, []);
  const now = new Date();
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  const sum = list
    .filter((i) => i.endedAtMs >= start)
    .reduce((acc, i) => acc + i.effectiveSeconds, 0);
  return Math.round(sum / 60);
}

export function streakDays(): number {
  const list = read<HistoryItem[]>(HISTORY_KEY, []);
  if (list.length === 0) return 0;
  const days = new Set(
    list.map((i) => {
      const d = new Date(i.endedAtMs);
      return `${d.getFullYear()}-${d.getMonth()}-${d.getDate()}`;
    }),
  );
  let streak = 0;
  const cursor = new Date();
  cursor.setHours(0, 0, 0, 0);
  for (;;) {
    const key = `${cursor.getFullYear()}-${cursor.getMonth()}-${cursor.getDate()}`;
    if (!days.has(key)) break;
    streak += 1;
    cursor.setDate(cursor.getDate() - 1);
  }
  return streak;
}

export function totalMetersAccumulated(): number {
  return read<number>(TOTAL_KEY, 0);
}

export function addTotalMeters(meters: number): void {
  write(TOTAL_KEY, totalMetersAccumulated() + Math.max(0, meters));
}

export function markRouteCompleted(routeId: string): void {
  const list = read<string[]>(COMPLETED_KEY, []);
  if (!list.includes(routeId)) {
    list.push(routeId);
    write(COMPLETED_KEY, list);
  }
}

export function isRouteCompleted(routeId: string): boolean {
  return read<string[]>(COMPLETED_KEY, []).includes(routeId);
}