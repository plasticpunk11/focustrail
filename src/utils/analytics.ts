import type { FocusSession, FocusTag } from '../types/focustrail';

export type StatsRange = 'day' | 'week' | 'month' | 'year';

export interface HeatmapCell {
  dateKey: string;
  label: string;
  minutes: number;
  sessionsCount: number;
  level: 0 | 1 | 2 | 3 | 4;
  topTagName: string | null;
}

export interface TrendBarItem {
  key: string;
  label: string;
  minutes: number;
  meters: number;
  sessionsCount: number;
}

export interface TagBreakdownItem {
  tagId: string;
  name: string;
  minutes: number;
  meters: number;
  sessionsCount: number;
  pct: number;
}

export interface HourlyBucket {
  hour: number;
  minutes: number;
  sessionsCount: number;
}

export function toDateKey(d: Date): string {
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

export function filterSessionsByRangeAndTag(
  sessions: FocusSession[],
  range: StatsRange,
  tagFilter: string | 'all'
): FocusSession[] {
  const now = new Date();
  const cutoff = new Date(now);
  if (range === 'day') {
    cutoff.setDate(now.getDate() - 13);
    cutoff.setHours(0, 0, 0, 0);
  } else if (range === 'week') {
    cutoff.setDate(now.getDate() - 7 * 8 + 1);
    cutoff.setHours(0, 0, 0, 0);
  } else if (range === 'month') {
    cutoff.setMonth(now.getMonth() - 5, 1);
    cutoff.setHours(0, 0, 0, 0);
  } else {
    cutoff.setMonth(0, 1);
    cutoff.setHours(0, 0, 0, 0);
  }

  return sessions.filter((s) => {
    if (tagFilter !== 'all' && (s.tagId ?? 'tag-explore') !== tagFilter) {
      return false;
    }
    const dt = new Date(s.endedAt || s.startedAt);
    return dt >= cutoff;
  });
}

export function buildHeatmapGrid(
  sessions: FocusSession[],
  dailyMinutesByDate: Record<string, number>,
  focusTags: FocusTag[],
  tagFilter: string | 'all',
  weeks = 16
): HeatmapCell[][] {
  const byDateMinutes = new Map<string, number>();
  const byDateCount = new Map<string, number>();
  const byDateTagMinutes = new Map<string, Map<string, number>>();

  sessions.forEach((s) => {
    const tid = s.tagId ?? 'tag-explore';
    if (tagFilter !== 'all' && tid !== tagFilter) return;
    const key = toDateKey(new Date(s.endedAt || s.startedAt));
    const mins = Math.round(s.effectiveSeconds / 60);
    byDateMinutes.set(key, (byDateMinutes.get(key) ?? 0) + mins);
    byDateCount.set(key, (byDateCount.get(key) ?? 0) + 1);

    let tagMap = byDateTagMinutes.get(key);
    if (!tagMap) {
      tagMap = new Map();
      byDateTagMinutes.set(key, tagMap);
    }
    tagMap.set(tid, (tagMap.get(tid) ?? 0) + mins);
  });

  // Merge dailyMinutesByDate when viewing 'all' tags so manual daily totals remain synced
  if (tagFilter === 'all') {
    Object.entries(dailyMinutesByDate).forEach(([k, v]) => {
      if ((byDateMinutes.get(k) ?? 0) < v) {
        byDateMinutes.set(k, v);
      }
    });
  }

  const today = new Date();
  today.setHours(0, 0, 0, 0);
  // Align end of grid to Saturday of current week (Sunday=0..Saturday=6)
  const dayOfWeek = today.getDay();
  const totalDays = weeks * 7;
  const start = new Date(today);
  start.setDate(today.getDate() - (totalDays - 1 - (6 - dayOfWeek)));

  const tagNameMap = new Map(focusTags.map((t) => [t.id, t.name]));
  const columns: HeatmapCell[][] = [];

  for (let w = 0; w < weeks; w++) {
    const col: HeatmapCell[] = [];
    for (let d = 0; d < 7; d++) {
      const cur = new Date(start);
      cur.setDate(start.getDate() + w * 7 + d);
      const dateKey = toDateKey(cur);
      const isFuture = cur > today;
      const minutes = isFuture ? 0 : byDateMinutes.get(dateKey) ?? 0;
      const sessionsCount = isFuture ? 0 : byDateCount.get(dateKey) ?? 0;

      let level: 0 | 1 | 2 | 3 | 4 = 0;
      if (minutes >= 120) level = 4;
      else if (minutes >= 60) level = 3;
      else if (minutes >= 30) level = 2;
      else if (minutes > 0) level = 1;

      let topTagName: string | null = null;
      const tagMap = byDateTagMinutes.get(dateKey);
      if (tagMap && tagMap.size > 0) {
        let bestId = '';
        let bestMin = -1;
        tagMap.forEach((m, id) => {
          if (m > bestMin) {
            bestMin = m;
            bestId = id;
          }
        });
        topTagName = tagNameMap.get(bestId) ?? '静心探索';
      }

      col.push({
        dateKey,
        label: `${cur.getMonth() + 1}月${cur.getDate()}日`,
        minutes,
        sessionsCount,
        level,
        topTagName,
      });
    }
    columns.push(col);
  }

  return columns;
}

export function buildTrendBars(
  sessions: FocusSession[],
  dailyMinutesByDate: Record<string, number>,
  range: StatsRange,
  tagFilter: string | 'all'
): TrendBarItem[] {
  const now = new Date();
  now.setHours(0, 0, 0, 0);

  const filtered = sessions.filter(
    (s) => tagFilter === 'all' || (s.tagId ?? 'tag-explore') === tagFilter
  );

  if (range === 'day') {
    const items: TrendBarItem[] = [];
    for (let i = 13; i >= 0; i--) {
      const d = new Date(now);
      d.setDate(now.getDate() - i);
      const key = toDateKey(d);
      const daySess = filtered.filter(
        (s) => toDateKey(new Date(s.endedAt || s.startedAt)) === key
      );
      const sessMins = daySess.reduce((acc, s) => acc + Math.round(s.effectiveSeconds / 60), 0);
      const fallbackMins = tagFilter === 'all' ? dailyMinutesByDate[key] ?? 0 : 0;
      items.push({
        key,
        label: `${d.getMonth() + 1}/${d.getDate()}`,
        minutes: Math.max(sessMins, fallbackMins),
        meters: daySess.reduce((acc, s) => acc + s.metersEarned, 0),
        sessionsCount: daySess.length,
      });
    }
    return items;
  }

  if (range === 'week') {
    const items: TrendBarItem[] = [];
    for (let w = 7; w >= 0; w--) {
      const end = new Date(now);
      end.setDate(now.getDate() - w * 7);
      const start = new Date(end);
      start.setDate(end.getDate() - 6);

      const weekSess = filtered.filter((s) => {
        const dt = new Date(s.endedAt || s.startedAt);
        dt.setHours(0, 0, 0, 0);
        return dt >= start && dt <= end;
      });

      let mins = weekSess.reduce((acc, s) => acc + Math.round(s.effectiveSeconds / 60), 0);
      if (tagFilter === 'all') {
        let dailySum = 0;
        for (let k = 0; k < 7; k++) {
          const cur = new Date(start);
          cur.setDate(start.getDate() + k);
          dailySum += dailyMinutesByDate[toDateKey(cur)] ?? 0;
        }
        mins = Math.max(mins, dailySum);
      }

      items.push({
        key: toDateKey(start),
        label: w === 0 ? '本周' : `${start.getMonth() + 1}/${start.getDate()}`,
        minutes: mins,
        meters: weekSess.reduce((acc, s) => acc + s.metersEarned, 0),
        sessionsCount: weekSess.length,
      });
    }
    return items;
  }

  if (range === 'month') {
    const items: TrendBarItem[] = [];
    for (let m = 5; m >= 0; m--) {
      const d = new Date(now.getFullYear(), now.getMonth() - m, 1);
      const ym = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
      const monthSess = filtered.filter(
        (s) => toDateKey(new Date(s.endedAt || s.startedAt)).startsWith(ym)
      );
      items.push({
        key: ym,
        label: `${d.getMonth() + 1}月`,
        minutes: monthSess.reduce((acc, s) => acc + Math.round(s.effectiveSeconds / 60), 0),
        meters: monthSess.reduce((acc, s) => acc + s.metersEarned, 0),
        sessionsCount: monthSess.length,
      });
    }
    return items;
  }

  // year: 12 months of current year
  const year = now.getFullYear();
  const items: TrendBarItem[] = [];
  for (let m = 0; m < 12; m++) {
    const ym = `${year}-${String(m + 1).padStart(2, '0')}`;
    const monthSess = filtered.filter(
      (s) => toDateKey(new Date(s.endedAt || s.startedAt)).startsWith(ym)
    );
    items.push({
      key: ym,
      label: `${m + 1}月`,
      minutes: monthSess.reduce((acc, s) => acc + Math.round(s.effectiveSeconds / 60), 0),
      meters: monthSess.reduce((acc, s) => acc + s.metersEarned, 0),
      sessionsCount: monthSess.length,
    });
  }
  return items;
}

export function buildTagBreakdown(
  sessions: FocusSession[],
  focusTags: FocusTag[],
  range: StatsRange
): TagBreakdownItem[] {
  const scoped = filterSessionsByRangeAndTag(sessions, range, 'all');
  const map = new Map<string, { minutes: number; meters: number; count: number }>();

  scoped.forEach((s) => {
    const id = s.tagId ?? 'tag-explore';
    const prev = map.get(id) ?? { minutes: 0, meters: 0, count: 0 };
    map.set(id, {
      minutes: prev.minutes + Math.max(1, Math.round(s.effectiveSeconds / 60)),
      meters: prev.meters + s.metersEarned,
      count: prev.count + 1,
    });
  });

  const totalMinutes = Array.from(map.values()).reduce((acc, v) => acc + v.minutes, 0) || 1;
  const tagNameMap = new Map(focusTags.map((t) => [t.id, t.name]));

  return Array.from(map.entries())
    .map(([tagId, v]) => ({
      tagId,
      name: tagNameMap.get(tagId) ?? '静心探索',
      minutes: v.minutes,
      meters: v.meters,
      sessionsCount: v.count,
      pct: Math.round((v.minutes / totalMinutes) * 100),
    }))
    .sort((a, b) => b.minutes - a.minutes);
}

export function buildHourlyDistribution(
  sessions: FocusSession[],
  range: StatsRange,
  tagFilter: string | 'all'
): { buckets: HourlyBucket[]; peakWindowLabel: string } {
  const scoped = filterSessionsByRangeAndTag(sessions, range, tagFilter);
  const buckets: HourlyBucket[] = Array.from({ length: 24 }, (_, hour) => ({
    hour,
    minutes: 0,
    sessionsCount: 0,
  }));

  scoped.forEach((s) => {
    const d = new Date(s.startedAt || s.endedAt);
    const h = d.getHours();
    buckets[h].minutes += Math.max(1, Math.round(s.effectiveSeconds / 60));
    buckets[h].sessionsCount += 1;
  });

  // Find best 2-hour sliding window
  let bestHour = 9;
  let bestSum = -1;
  for (let h = 0; h < 23; h++) {
    const sum = buckets[h].minutes + buckets[h + 1].minutes;
    if (sum > bestSum) {
      bestSum = sum;
      bestHour = h;
    }
  }

  const peakWindowLabel =
    bestSum > 0
      ? `${String(bestHour).padStart(2, '0')}:00–${String(bestHour + 2).padStart(2, '0')}:00`
      : '暂无足够记录';

  return { buckets, peakWindowLabel };
}
