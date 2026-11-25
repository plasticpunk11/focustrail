import React, { useMemo, useState } from 'react';
import {
  buildHeatmapGrid,
  buildHourlyDistribution,
  buildTagBreakdown,
  buildTrendBars,
  filterSessionsByRangeAndTag,
  HeatmapCell,
  StatsRange,
} from '../utils/analytics';
import { useAppStore } from '../store/useAppStore';
import { formatDurationCompact } from '../utils/geo';

const RANGE_OPTIONS: { key: StatsRange; label: string }[] = [
  { key: 'day', label: '日' },
  { key: 'week', label: '周' },
  { key: 'month', label: '月' },
  { key: 'year', label: '年' },
];

export const FocusAnalyticsPanel: React.FC = () => {
  const { state } = useAppStore();
  const [range, setRange] = useState<StatsRange>('week');
  const [tagFilter, setTagFilter] = useState<string | 'all'>('all');
  const [selectedCell, setSelectedCell] = useState<HeatmapCell | null>(null);
  const [selectedBarKey, setSelectedBarKey] = useState<string | null>(null);

  const scopedSessions = useMemo(
    () => filterSessionsByRangeAndTag(state.sessions, range, tagFilter),
    [state.sessions, range, tagFilter]
  );

  const summary = useMemo(() => {
    const totalSec = scopedSessions.reduce((acc, s) => acc + s.effectiveSeconds, 0);
    const totalMeters = scopedSessions.reduce((acc, s) => acc + s.metersEarned, 0);
    const count = scopedSessions.length;
    const zeroDistractCount = scopedSessions.filter((s) => s.distractCount === 0).length;
    const purityPct = count > 0 ? Math.round((zeroDistractCount / count) * 100) : 100;

    const spanDays =
      range === 'day' ? 14 : range === 'week' ? 56 : range === 'month' ? 180 : 365;
    const activeDays = new Set(
      scopedSessions.map((s) => (s.endedAt || s.startedAt).slice(0, 10))
    ).size;
    const avgDailyMin =
      activeDays > 0 ? Math.round(totalSec / 60 / Math.max(1, Math.min(spanDays, activeDays))) : 0;

    return {
      totalSec,
      totalMeters,
      count,
      purityPct,
      avgDailyMin,
    };
  }, [scopedSessions, range]);

  const heatmapColumns = useMemo(
    () =>
      buildHeatmapGrid(
        state.sessions,
        state.dailyMinutesByDate,
        state.focusTags,
        tagFilter,
        16
      ),
    [state.sessions, state.dailyMinutesByDate, state.focusTags, tagFilter]
  );

  const trendBars = useMemo(
    () => buildTrendBars(state.sessions, state.dailyMinutesByDate, range, tagFilter),
    [state.sessions, state.dailyMinutesByDate, range, tagFilter]
  );

  const tagBreakdown = useMemo(
    () => buildTagBreakdown(state.sessions, state.focusTags, range),
    [state.sessions, state.focusTags, range]
  );

  const hourly = useMemo(
    () => buildHourlyDistribution(state.sessions, range, tagFilter),
    [state.sessions, range, tagFilter]
  );

  const maxTrendMinutes = Math.max(
    state.settings.dailyGoalMinutes || 60,
    ...trendBars.map((b) => b.minutes),
    30
  );
  const maxHourMinutes = Math.max(...hourly.buckets.map((b) => b.minutes), 15);
  const selectedBar = trendBars.find((b) => b.key === selectedBarKey) ?? null;

  const heatCellColorClass = (level: HeatmapCell['level']) => {
    if (level === 0) return 'bg-[var(--bg-elevated)]';
    if (level === 1) return 'bg-[var(--ink-primary)]/25';
    if (level === 2) return 'bg-[var(--ink-primary)]/45';
    if (level === 3) return 'bg-[var(--ink-primary)]/72';
    return 'bg-[var(--ink-primary)]';
  };

  return (
    <div className="space-y-6">
      {/* Range & Tag Filters */}
      <section className="space-y-3">
        <div className="grid grid-cols-4 gap-1 p-1 rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)]">
          {RANGE_OPTIONS.map((opt) => (
            <button
              key={opt.key}
              type="button"
              onClick={() => {
                setRange(opt.key);
                setSelectedBarKey(null);
              }}
              className={`min-h-[38px] rounded-xl text-xs font-medium transition-colors whitespace-nowrap ${
                range === opt.key
                  ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                  : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
              }`}
            >
              {opt.label}
            </button>
          ))}
        </div>

        <div className="flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
          <button
            type="button"
            onClick={() => setTagFilter('all')}
            className={`min-h-[36px] px-3 rounded-xl border text-xs whitespace-nowrap shrink-0 transition-colors ${
              tagFilter === 'all'
                ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent font-medium'
                : 'border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]'
            }`}
          >
            全部标签
          </button>
          {state.focusTags.map((tag) => (
            <button
              key={tag.id}
              type="button"
              onClick={() => setTagFilter(tag.id)}
              className={`min-h-[36px] px-3 rounded-xl border text-xs whitespace-nowrap shrink-0 transition-colors ${
                tagFilter === tag.id
                  ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent font-medium'
                  : 'border-[var(--hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]'
              }`}
            >
              {tag.name}
            </button>
          ))}
        </div>
      </section>

      {/* 1. Core Summary KPI Grid */}
      <section className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] grid grid-cols-2 divide-x divide-y divide-[var(--hairline)] overflow-hidden">
        <div className="p-4">
          <p className="text-[11px] text-[var(--ink-muted)]">周期累计专注</p>
          <p className="font-mono-tabular text-xl font-semibold mt-1">
            {formatDurationCompact(summary.totalSec)}
          </p>
        </div>
        <div className="p-4">
          <p className="text-[11px] text-[var(--ink-muted)]">行进里程产出</p>
          <p className="font-mono-tabular text-xl font-semibold mt-1">
            {(summary.totalMeters / 1000).toFixed(1)} km
          </p>
        </div>
        <div className="p-4">
          <p className="text-[11px] text-[var(--ink-muted)]">活跃日均专注</p>
          <p className="font-mono-tabular text-xl font-semibold mt-1">
            {summary.avgDailyMin} min
          </p>
        </div>
        <div className="p-4">
          <p className="text-[11px] text-[var(--ink-muted)]">零分心纯净率</p>
          <p className="font-mono-tabular text-xl font-semibold mt-1">
            {summary.purityPct}%
          </p>
        </div>
      </section>

      {/* 2. Trend Bar Chart */}
      <section className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-4">
        <div className="flex items-center justify-between gap-2">
          <div>
            <h2 className="text-sm font-semibold text-[var(--ink-primary)]">专注时长趋势</h2>
            <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
              {selectedBar
                ? `${selectedBar.label} · ${selectedBar.minutes} 分钟 · ${(selectedBar.meters / 1000).toFixed(2)} km`
                : '轻触柱条查看当日或当期明细'}
            </p>
          </div>
          {range === 'day' && (
            <span className="text-[10px] font-mono-tabular text-[var(--ink-muted)]">
              目标线 {state.settings.dailyGoalMinutes}m
            </span>
          )}
        </div>

        <div className="relative h-36 flex items-end gap-1.5 pt-4 pb-1">
          {range === 'day' && (
            <div
              className="pointer-events-none absolute left-0 right-0 border-t border-dashed border-[var(--ink-muted)]/45"
              style={{
                bottom: `${Math.min(
                  100,
                  ((state.settings.dailyGoalMinutes || 60) / maxTrendMinutes) * 100
                )}%`,
              }}
            />
          )}

          {trendBars.map((bar) => {
            const heightPct = bar.minutes > 0 ? Math.max(6, (bar.minutes / maxTrendMinutes) * 100) : 2;
            const isSelected = selectedBarKey === bar.key;
            return (
              <button
                key={bar.key}
                type="button"
                onClick={() => setSelectedBarKey(isSelected ? null : bar.key)}
                aria-label={`${bar.label} ${bar.minutes} 分钟`}
                className="flex-1 h-full flex flex-col justify-end items-center gap-1.5 group focus:outline-none"
              >
                <div className="w-full flex-1 flex items-end justify-center">
                  <div
                    className={`w-full max-w-[18px] rounded-t-md transition-all duration-200 ${
                      bar.minutes === 0
                        ? 'bg-[var(--bg-elevated)]'
                        : isSelected
                        ? 'bg-[var(--ink-primary)] ring-2 ring-[var(--ink-primary)]/30'
                        : 'bg-[var(--ink-primary)]/80 group-hover:bg-[var(--ink-primary)]'
                    }`}
                    style={{ height: `${heightPct}%` }}
                  />
                </div>
                <span className="text-[9px] font-mono-tabular text-[var(--ink-muted)] truncate max-w-full">
                  {bar.label}
                </span>
              </button>
            );
          })}
        </div>
      </section>

      {/* 3. 16-Week Forest-Style Contribution Heatmap */}
      <section className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-3.5">
        <div className="flex items-center justify-between gap-2">
          <div>
            <h2 className="text-sm font-semibold text-[var(--ink-primary)]">近 16 周专注热力图</h2>
            <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
              {selectedCell
                ? `${selectedCell.label} · ${selectedCell.minutes} 分钟${
                    selectedCell.topTagName ? ` · 主标签 ${selectedCell.topTagName}` : ''
                  }`
                : '每格代表一天专注强度，点击格子查看详情'}
            </p>
          </div>
          <div className="flex items-center gap-1 text-[10px] text-[var(--ink-muted)] shrink-0">
            <span>浅</span>
            {([0, 1, 2, 3, 4] as const).map((lvl) => (
              <span
                key={lvl}
                className={`w-2.5 h-2.5 rounded-[3px] ${heatCellColorClass(lvl)}`}
              />
            ))}
            <span>深</span>
          </div>
        </div>

        <div className="grid grid-cols-16 gap-1">
          {heatmapColumns.map((col, wIdx) => (
            <div key={wIdx} className="grid grid-rows-7 gap-1">
              {col.map((cell) => {
                const isSelected = selectedCell?.dateKey === cell.dateKey;
                return (
                  <button
                    key={cell.dateKey}
                    type="button"
                    onClick={() => setSelectedCell(isSelected ? null : cell)}
                    title={`${cell.label}: ${cell.minutes} 分钟`}
                    aria-label={`${cell.label} 专注 ${cell.minutes} 分钟`}
                    className={`aspect-square w-full rounded-[3px] transition-transform active:scale-90 ${heatCellColorClass(
                      cell.level
                    )} ${isSelected ? 'ring-2 ring-[var(--ink-primary)] scale-110' : ''}`}
                  />
                );
              })}
            </div>
          ))}
        </div>
      </section>

      {/* 4. Focus Tag Breakdown */}
      <section className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-4">
        <div className="flex items-center justify-between">
          <h2 className="text-sm font-semibold text-[var(--ink-primary)]">专注标签时间分布</h2>
          <span className="text-[11px] font-mono-tabular text-[var(--ink-muted)]">
            共 {summary.count} 次专注
          </span>
        </div>

        {tagBreakdown.length === 0 ? (
          <p className="text-xs text-[var(--ink-muted)] py-3 text-center">
            当前筛选周期内暂无该标签记录
          </p>
        ) : (
          <div className="space-y-3">
            {tagBreakdown.map((item) => (
              <div key={item.tagId} className="space-y-1.5">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-medium text-[var(--ink-primary)]">{item.name}</span>
                  <span className="font-mono-tabular text-[var(--ink-secondary)]">
                    {item.minutes} 分钟 · {item.pct}%
                  </span>
                </div>
                <div className="w-full h-1.5 rounded-full bg-[var(--bg-elevated)] overflow-hidden">
                  <div
                    className="h-full rounded-full bg-[var(--ink-primary)] transition-all duration-500"
                    style={{ width: `${Math.max(4, item.pct)}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        )}
      </section>

      {/* 5. 24-Hour Peak Focus Rhythm */}
      <section className="rounded-3xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-5 space-y-3.5">
        <div className="flex items-center justify-between gap-2">
          <div>
            <h2 className="text-sm font-semibold text-[var(--ink-primary)]">全天黄金专注时段</h2>
            <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
              高效窗口：{hourly.peakWindowLabel}
            </p>
          </div>
          <span className="text-[11px] font-mono-tabular text-[var(--ink-muted)]">00–23 时</span>
        </div>

        <div className="h-20 flex items-end gap-[3px]">
          {hourly.buckets.map((b) => {
            const pct = b.minutes > 0 ? Math.max(10, (b.minutes / maxHourMinutes) * 100) : 4;
            return (
              <div
                key={b.hour}
                title={`${String(b.hour).padStart(2, '0')}:00 · ${b.minutes} 分钟`}
                className="flex-1 h-full flex items-end"
              >
                <div
                  className={`w-full rounded-t-[2px] ${
                    b.minutes > 0 ? 'bg-[var(--ink-primary)]/85' : 'bg-[var(--bg-elevated)]'
                  }`}
                  style={{ height: `${pct}%` }}
                />
              </div>
            );
          })}
        </div>

        <div className="flex items-center justify-between text-[10px] font-mono-tabular text-[var(--ink-muted)]">
          <span>00:00</span>
          <span>06:00</span>
          <span>12:00</span>
          <span>18:00</span>
          <span>23:00</span>
        </div>
      </section>
    </div>
  );
};
