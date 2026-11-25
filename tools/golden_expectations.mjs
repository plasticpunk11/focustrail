/**
 * 生成 Phase 1 对拍基准（Node 侧执行 Web 原逻辑）。
 *
 * 用法：node tools/golden_expectations.mjs
 * 产物：focustrail_flutter/test/fixtures/golden_expectations.json
 *
 * 覆盖：结算 120 组、叙事 100 组、分析 16 组、成就、连续天数。
 * 所有「今天」均锚定到固定本地时刻，保证可重复。
 */
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { mock } from 'node:test';

import { ACHIEVEMENTS } from '../src/data/achievements.ts';
import { DEFAULT_FOCUS_TAGS, TRAIL_ENCOUNTERS } from '../src/data/encounters.ts';
import { ROUTES } from '../src/data/routes.ts';
import { buildCumulativeTrack, getPositionAtMeters } from '../src/utils/geo.ts';
import {
  assembleMomentOutputs,
  getSegmentIndexForProgress,
  getWeatherForRouteElevation,
  pickPendingMomentIfDue,
} from '../src/data/trailJournals.ts';
import {
  buildHeatmapGrid,
  buildHourlyDistribution,
  buildTagBreakdown,
  buildTrendBars,
  filterSessionsByRangeAndTag,
  toDateKey,
} from '../src/utils/analytics.ts';

const ROOT = dirname(dirname(fileURLToPath(import.meta.url)));
const OUT = join(
  ROOT,
  'focustrail_flutter',
  'test',
  'fixtures',
  'golden_expectations.json',
);

const ANCHOR = new Date(2026, 10, 21, 10, 0, 0);
mock.timers.enable({ apis: ['Date'], now: ANCHOR.getTime() });

const pad = (n) => String(n).padStart(2, '0');

function past(daysAgo, hour, minute = 0) {
  const d = new Date(Date.now() - daysAgo * 86400000);
  d.setHours(hour, minute, 0, 0);
  return d.toISOString();
}

function makeTrackPosition(route, ratio) {
  const pts = route.coordinates;
  const t = Math.max(0, Math.min(1, ratio)) * (pts.length - 1);
  const i = Math.floor(t);
  const j = Math.min(pts.length - 1, i + 1);
  const f = t - i;
  return {
    lat: pts[i].lat + (pts[j].lat - pts[i].lat) * f,
    lng: pts[i].lng + (pts[j].lng - pts[i].lng) * f,
    ele: Math.round(pts[i].ele + (pts[j].ele - pts[i].ele) * f),
  };
}

// ---------------------------------------------------------------- 结算
const RATES = [50, 100, 200];
const PREV_SCENARIOS = [
  { name: 'new', ratio: 0 },
  { name: 'quarter', ratio: 0.25 },
  { name: 'near', ratio: null, offsetMeters: -100 },
  { name: 'almostOverflow', ratio: null, offsetMeters: -1 },
];
const EFFECTIVE_BY_PREV = [90, 600, 1800, 5400];

const settlement = [];
for (const route of ROUTES) {
  const total = route.distanceKm * 1000;
  PREV_SCENARIOS.forEach((scenario, si) => {
    const prev = scenario.ratio == null
      ? Math.max(0, total + scenario.offsetMeters)
      : total * scenario.ratio;
    const effectiveSeconds = EFFECTIVE_BY_PREV[si];
    const prevHits = [0];
    for (const rate of RATES) {
      const metersEarned = (effectiveSeconds / 60) * rate;
      const rawNewMeters = prev + metersEarned;
      const overflowMeters = Math.max(0, rawNewMeters - total);
      const newWalkedMeters = Math.min(total, rawNewMeters);
      const justFinished = prev < total && newWalkedMeters >= total;
      const newlyHit = [];
      route.milestones.forEach((m, idx) => {
        if (!prevHits.includes(idx) && newWalkedMeters >= m.km * 1000 - 1) {
          newlyHit.push(idx);
        }
      });
      const encounters = [];
      route.milestones.forEach((m, idx) => {
        if (idx === 0 || newWalkedMeters < m.km * 1000 - 1) return;
        const enc = TRAIL_ENCOUNTERS.find(
          (e) => e.routeId === route.id && e.milestoneIndex === idx,
        );
        if (enc) encounters.push(enc.id);
      });
      settlement.push({
        caseKey: `${route.id}/${scenario.name}/${rate}`,
        routeId: route.id,
        prevWalkedMeters: prev,
        prevHitMilestoneIndices: prevHits,
        effectiveSeconds,
        convertRate: rate,
        expected: {
          effectiveSeconds: Math.max(effectiveSeconds, 1),
          metersEarned,
          prevWalkedMeters: prev,
          rawNewMeters,
          overflowMeters,
          newWalkedMeters,
          totalRouteMeters: total,
          justFinished,
          newlyHitMilestoneIndices: newlyHit,
          newlyUnlockedEncounterIds: encounters,
          souvenirId: justFinished ? route.souvenir.id : null,
        },
      });
    }
  });
}

// ---------------------------------------------------------------- 叙事
function makeMoment(route, segmentIndex, kind, elevationM, index) {
  return {
    id: `pending-${index}`,
    kind,
    triggerMeters: 0,
    milestoneName: route.id,
    elevationM,
    weather: '固定天气',
    briefHint: '',
    segmentIndex,
    triggeredAtIso: new Date().toISOString(),
  };
}

const pickCases = [];
for (const route of ROUTES) {
  const counts = [0, 1, 2, 3, 4, 5];
  counts.forEach((count, i) => {
    const existingMoments = Array.from({ length: count }, (_, k) =>
      makeMoment(route, k % 4, k % 2 === 0 ? 'photo' : 'journal', 1000 + k, k),
    );
    const ratio = [0.1, 0.3, 0.45, 0.65, 0.8, 0.95][i];
    const pos = makeTrackPosition(route, ratio);
    const effectiveSeconds = [180, 480, 900, 1380, 2100, 3000][i];
    const expected = pickPendingMomentIfDue({
      route,
      effectiveSeconds,
      currentWalkedMeters: route.distanceKm * 1000 * ratio,
      currentElevationM: 1234.56,
      existingMoments,
    });
    pickCases.push({
      caseKey: `${route.id}/pick/${count}`,
      routeId: route.id,
      effectiveSeconds,
      currentWalkedMeters: route.distanceKm * 1000 * ratio,
      currentElevationM: 1234.56,
      existingMomentsCount: count,
      expected,
      // 仅用于自检当前路由插值（避免歧义）
      probe: pos,
    });
  });
}

const assembleCases = [];
for (const route of ROUTES) {
  const total = route.distanceKm * 1000;
  const scenarios = [
    {
      name: 'synthJournal',
      effectiveSeconds: 600,
      abandoned: false,
      pendingMoments: [],
      focusTagIndex: 0,
    },
    {
      name: 'mixedThree',
      effectiveSeconds: 900,
      abandoned: false,
      focusTagIndex: 3,
      pendingMoments: [
        makeMoment(route, 0, 'journal', 1200, 0),
        makeMoment(route, 1, 'photo', 1500, 1),
        makeMoment(route, 2, 'journal', 1800, 2),
      ],
    },
    {
      name: 'duplicatePhoto',
      effectiveSeconds: 720,
      abandoned: false,
      focusTagIndex: 1,
      pendingMoments: [
        makeMoment(route, 0, 'photo', 1000, 0),
        makeMoment(route, 0, 'photo', 1100, 1),
        makeMoment(route, 0, 'journal', 1200, 2),
      ],
    },
    {
      name: 'abandonedEarly',
      effectiveSeconds: 200,
      abandoned: true,
      pendingMoments: [
        makeMoment(route, 0, 'journal', 1000, 0),
        makeMoment(route, 1, 'photo', 1200, 1),
      ],
      focusTagIndex: 4,
    },
  ];

  for (const scenario of scenarios) {
    const focusTag = DEFAULT_FOCUS_TAGS[scenario.focusTagIndex];
    const outputs = assembleMomentOutputs({
      route,
      pendingMoments: scenario.pendingMoments,
      focusTag,
      effectiveSeconds: scenario.effectiveSeconds,
      sessionId: `sess-golden-${route.id}`,
      abandoned: scenario.abandoned,
    });
    assembleCases.push({
      caseKey: `${route.id}/assemble/${scenario.name}`,
      routeId: route.id,
      effectiveSeconds: scenario.effectiveSeconds,
      abandoned: scenario.abandoned,
      focusTagId: focusTag.id,
      pendingMoments: scenario.pendingMoments,
      expected: outputs,
    });
  }
}

// ---------------------------------------------------------------- 分析数据
const SESSION_SPECS = [
  ['sess-demo-0', 'trek-wugong-demo', 'wugongshan-classic', 0, 9, 25, 'tag-work', 0, 'countdown'],
  ['sess-demo-1', 'trek-wugong-demo', 'wugongshan-classic', 1, 20, 48, 'tag-read', 1, 'countdown'],
  ['sess-demo-2', 'trek-wugong-demo', 'wugongshan-classic', 2, 9, 25, 'tag-work', 0, 'countup'],
  ['sess-demo-3', 'trek-fuji-paused', 'fuji-yoshida', 3, 21, 42, 'tag-study', 0, 'countdown'],
  ['sess-demo-4', 'trek-xiangshan-done', 'xiangshan-loop', 4, 15, 60, 'tag-write', 0, 'countdown'],
  ['sess-demo-5', 'trek-xiangshan-done', 'xiangshan-loop', 6, 10, 60, 'tag-work', 0, 'countdown'],
  ['sess-demo-6', 'trek-gedisi-done', 'gedisi-canyon', 9, 9, 45, 'tag-study', 0, 'countdown'],
  ['sess-demo-7', 'trek-gedisi-done', 'gedisi-canyon', 11, 14, 55, 'tag-read', 1, 'countup'],
  ['sess-demo-8', 'trek-gedisi-done', 'gedisi-canyon', 14, 10, 40, 'tag-work', 0, 'countdown'],
  ['sess-demo-9', 'trek-gedisi-done', 'gedisi-canyon', 18, 20, 35, 'tag-write', 0, 'countdown'],
  ['sess-demo-10', 'trek-gedisi-done', 'gedisi-canyon', 23, 9, 50, 'tag-study', 0, 'countdown'],
  ['sess-demo-11', 'trek-gedisi-done', 'gedisi-canyon', 29, 16, 30, 'tag-explore', 0, 'countup'],
  ['sess-demo-12', 'trek-gedisi-done', 'gedisi-canyon', 35, 10, 65, 'tag-work', 0, 'countdown'],
  ['sess-demo-13', 'trek-gedisi-done', 'gedisi-canyon', 44, 21, 45, 'tag-read', 0, 'countdown'],
  ['sess-demo-14', 'trek-gedisi-done', 'gedisi-canyon', 56, 9, 75, 'tag-study', 1, 'countdown'],
  ['sess-demo-15', 'trek-gedisi-done', 'gedisi-canyon', 72, 11, 50, 'tag-work', 0, 'countup'],
];

const sessions = SESSION_SPECS.map((spec) => {
  const [id, trekId, routeId, daysAgo, hour, minutes, tagId, distractCount, timerMode] = spec;
  const effSec = minutes * 60;
  return {
    id,
    trekId,
    routeId,
    startedAt: past(daysAgo, hour, 0),
    endedAt: past(daysAgo, hour, minutes),
    effectiveSeconds: effSec,
    metersEarned: minutes * 100,
    pauseSeconds: 0,
    distractSeconds: distractCount * 24,
    distractCount,
    convertRate: 100,
    tagId,
    timerMode,
    plannedSeconds: timerMode === 'countdown' ? effSec : undefined,
  };
});

const dailyMinutesByDate = {};
for (const s of sessions) {
  const key = toDateKey(new Date(s.endedAt));
  dailyMinutesByDate[key] =
    (dailyMinutesByDate[key] ?? 0) + Math.round(s.effectiveSeconds / 60);
}

const ranges = ['day', 'week', 'month', 'year'];
const tagFilters = ['all', 'tag-work', 'tag-read', 'tag-explore'];
const analyticsRanges = [];
for (const range of ranges) {
  for (const tagFilter of tagFilters) {
    const filtered = filterSessionsByRangeAndTag(sessions, range, tagFilter);
    analyticsRanges.push({
      range,
      tagFilter,
      filteredSessionIds: filtered.map((s) => s.id),
      trendBars: buildTrendBars(
        sessions,
        dailyMinutesByDate,
        range,
        tagFilter,
      ),
      hourly: buildHourlyDistribution(sessions, range, tagFilter),
    });
  }
}

const tagBreakdown = ranges.map((range) => ({
  range,
  items: buildTagBreakdown(sessions, DEFAULT_FOCUS_TAGS, range),
}));

const heatmaps = ['all', 'tag-work'].map((tagFilter) => ({
  tagFilter,
  weeks: 16,
  columns: buildHeatmapGrid(
    sessions,
    dailyMinutesByDate,
    DEFAULT_FOCUS_TAGS,
    tagFilter,
    16,
  ),
}));

// ---------------------------------------------------------------- 成就 / streak
const treks = [
  {
    id: 'trek-wugong-demo',
    routeId: 'wugongshan-classic',
    status: 'active',
    walkedMeters: 9800,
    focusSecondsTotal: 5880,
    distractionCount: 1,
    abandonCount: 0,
    startedAt: past(2, 10, 15),
    updatedAt: new Date().toISOString(),
    hitMilestoneIndices: [0],
  },
  {
    id: 'trek-fuji-paused',
    routeId: 'fuji-yoshida',
    status: 'paused',
    walkedMeters: 4200,
    focusSecondsTotal: 2520,
    distractionCount: 0,
    abandonCount: 0,
    startedAt: past(3, 17, 20),
    updatedAt: past(2, 10, 15),
    hitMilestoneIndices: [0],
  },
  {
    id: 'trek-xiangshan-done',
    routeId: 'xiangshan-loop',
    status: 'finished',
    walkedMeters: 12000,
    focusSecondsTotal: 7200,
    distractionCount: 0,
    abandonCount: 0,
    startedAt: past(6, 9, 0),
    updatedAt: past(4, 16, 0),
    finishedAt: past(4, 16, 0),
    hitMilestoneIndices: [0, 1, 2, 3],
  },
  {
    id: 'trek-gedisi-done',
    routeId: 'gedisi-canyon',
    status: 'finished',
    walkedMeters: 10000,
    focusSecondsTotal: 6000,
    distractionCount: 2,
    abandonCount: 0,
    startedAt: past(72, 11, 0),
    updatedAt: past(9, 9, 45),
    finishedAt: past(9, 9, 45),
    hitMilestoneIndices: [0, 1, 2],
  },
];

const totalFocusSeconds = treks.reduce((a, t) => a + t.focusSecondsTotal, 0);
const totalWalkedMeters = treks.reduce((a, t) => a + t.walkedMeters, 0);
const completedTreks = treks.filter((t) => t.status === 'finished');

const achievementProgress = ACHIEVEMENTS.map((a) => {
  let current = 0;
  if (a.id === 'ach-first-step') current = sessions.length;
  else if (a.id === 'ach-first-finish' || a.id === 'ach-three-peaks') {
    current = completedTreks.length;
  } else if (a.id === 'ach-ten-hours') {
    current = Math.floor(totalFocusSeconds / 3600);
  } else if (a.id === 'ach-hundred-km') {
    current = Math.floor(totalWalkedMeters / 1000);
  } else if (a.id === 'ach-zero-distract') {
    current = sessions.filter((s) => s.distractCount === 0).length;
  }
  return {
    id: a.id,
    current: Math.min(a.target, current),
    target: a.target,
    unlocked: current >= a.target,
  };
});

const today = toDateKey(new Date());
const yesterday = toDateKey(new Date(Date.now() - 86400000));
const streaks = [
  { lastActiveDate: today, current: 5, expected: 5 },
  { lastActiveDate: yesterday, current: 5, expected: 6 },
  { lastActiveDate: '2026-01-01', current: 9, expected: 1 },
  { lastActiveDate: '', current: 0, expected: 1 },
].map((c) => ({ ...c, today, yesterday }));

// ---------------------------------------------------------------- 海拔剖面
// 直译 src/components/ElevationProfile.tsx 的 SVG 几何，供 Dart 侧逐点比对。
const ELEVATION_WALKED_RATIOS = [0, 0.37, 0.72, 1];
function buildElevationProfile(route, walkedMeters) {
  const width = 320;
  const height = 104;
  const padX = 12;
  const padY = 18;
  const track = buildCumulativeTrack(route.coordinates, route.distanceKm);
  const totalM = route.distanceKm * 1000 || 1;
  const eles = route.coordinates.map((c) => c.ele);
  const minE = Math.min(...eles);
  const maxE = Math.max(...eles);
  const spanE = Math.max(100, maxE - minE);
  const toX = (m) => padX + (m / totalM) * (width - padX * 2);
  const toY = (e) => height - padY - ((e - minE) / spanE) * (height - padY * 2);
  const points = route.coordinates.map((c, idx) => ({
    x: toX(track.cumMeters[idx]),
    y: toY(c.ele),
  }));
  const milestones = route.milestones.map((m) => {
    const pos = getPositionAtMeters(track, m.km * 1000);
    return {
      name: m.name,
      x: toX(m.km * 1000),
      y: toY(pos.ele),
      reached: walkedMeters >= m.km * 1000 - 1,
    };
  });
  const clamped = Math.max(0, Math.min(totalM, walkedMeters));
  const current = getPositionAtMeters(track, walkedMeters);
  return {
    minEle: minE,
    maxEle: maxE,
    points,
    milestones,
    walkedX: toX(clamped),
    walkedY: toY(current.ele),
  };
}
const elevationProfiles = [];
for (const route of ROUTES) {
  for (const ratio of ELEVATION_WALKED_RATIOS) {
    const walkedMeters = route.distanceKm * 1000 * ratio;
    elevationProfiles.push({
      routeId: route.id,
      walkedMeters,
      expected: buildElevationProfile(route, walkedMeters),
    });
  }
}

const payload = {
  anchorIso: new Date().toISOString(),
  anchorLocal: `${ANCHOR.getFullYear()}-${pad(ANCHOR.getMonth() + 1)}-${pad(ANCHOR.getDate())}T${pad(ANCHOR.getHours())}:${pad(ANCHOR.getMinutes())}:00`,
  counts: {
    settlement: settlement.length,
    pick: pickCases.length,
    assemble: assembleCases.length,
    analyticsRanges: analyticsRanges.length,
  },
  settlement,
  elevation: elevationProfiles,
  narrative: { pick: pickCases, assemble: assembleCases },
  analytics: {
    sessions,
    dailyMinutesByDate,
    ranges: analyticsRanges,
    tagBreakdown,
    heatmaps,
  },
  achievements: {
    sessionsCount: sessions.length,
    totalFocusSeconds,
    totalWalkedMeters,
    completedTrekCount: completedTreks.length,
    expected: achievementProgress,
  },
  streaks,
};

mkdirSync(dirname(OUT), { recursive: true });
const serialized = JSON.stringify(payload, null, 2).replaceAll(
  '/src/assets/images/',
  'assets/images/',
);
writeFileSync(OUT, `${serialized}\n`, 'utf8');

const totalCases =
  settlement.length + pickCases.length + assembleCases.length +
  analyticsRanges.length + tagBreakdown.length + heatmaps.length +
  achievementProgress.length + streaks.length;
console.log(
  `[golden_expectations] ok: settlement=${settlement.length}, pick=${pickCases.length}, ` +
    `assemble=${assembleCases.length}, analyticsRanges=${analyticsRanges.length}, ` +
    `totalCases=${totalCases}`,
);
console.log(`  → ${OUT}`);

mock.timers.reset();