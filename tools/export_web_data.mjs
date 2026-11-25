/**
 * 一次性导出 Web 端静态目录数据到 Flutter assets/data/*.json。
 *
 * 用法：node tools/export_web_data.mjs
 *
 * 数据源为 src/data/*.ts（Node 24 原生剥离 TypeScript 类型后直接 import），
 * 不做任何手抄，导出后做结构/数量自检，失败即退出码 1。
 */
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import { ACHIEVEMENTS } from '../src/data/achievements.ts';
import { DEFAULT_FOCUS_TAGS, TRAIL_ENCOUNTERS } from '../src/data/encounters.ts';
import { ROUTES } from '../src/data/routes.ts';
import {
  MAP_REGION_PRESETS,
  ROUTE_SHORT_PLACE_LABELS,
  TRAIL_LANDMARKS,
} from '../src/data/trailLandmarks.ts';
import { ROUTE_NARRATIVES } from '../src/data/trailJournals.ts';

const ROOT = dirname(dirname(fileURLToPath(import.meta.url)));
const OUT_DIR = join(ROOT, 'focustrail_flutter', 'assets', 'data');

/** Web 的图片路径统一映射为 Flutter asset 路径。 */
function toAssetPath(url) {
  if (typeof url !== 'string') return url;
  return url.replace(/^\/src\/assets\/images\//, 'assets/images/');
}

function withCover(route) {
  return { ...route, coverImage: toAssetPath(route.coverImage) };
}

function withPhoto(segment) {
  return { ...segment, photoUrl: toAssetPath(segment.photoUrl) };
}

function check(condition, message) {
  if (!condition) {
    throw new Error(`[export_web_data] 校验失败：${message}`);
  }
}

const routes = ROUTES.map(withCover);
const narratives = Object.fromEntries(
  Object.entries(ROUTE_NARRATIVES).map(([routeId, segments]) => [
    routeId,
    segments.map(withPhoto),
  ]),
);
const narrativeRoutes = Object.keys(narratives).length;
const narrativeSegments = Object.values(narratives).reduce(
  (sum, list) => sum + list.length,
  0,
);

check(routes.length === 10, `routes 应为 10，实际 ${routes.length}`);
check(
  TRAIL_ENCOUNTERS.length === 29,
  `encounters 应为 29，实际 ${TRAIL_ENCOUNTERS.length}`,
);
check(DEFAULT_FOCUS_TAGS.length === 5, '内置标签应为 5');
check(TRAIL_LANDMARKS.length === 21, `landmarks 应为 21，实际 ${TRAIL_LANDMARKS.length}`);
check(MAP_REGION_PRESETS.length === 6, '区域预设应为 6');
check(ACHIEVEMENTS.length === 6, '成就应为 6');
check(narrativeRoutes === 10, `叙事路线应为 10，实际 ${narrativeRoutes}`);
check(narrativeSegments === 40, `叙事段应为 40，实际 ${narrativeSegments}`);
check(
  Object.keys(ROUTE_SHORT_PLACE_LABELS).length === 10,
  '路线短标签应为 10',
);

for (const route of routes) {
  check(route.coordinates.length > 0, `${route.id} 缺少坐标`);
  check(route.milestones.at(-1)?.isFinish === true, `${route.id} 末位里程碑需 isFinish`);
  for (const m of route.milestones) {
    check(!m.name.includes('/src/assets/'), `${route.id} 里程碑数据异常`);
  }
  check(route.milestones[0].km === 0, `${route.id} 首个里程碑 km 必须为 0`);
  for (let i = 1; i < route.milestones.length; i += 1) {
    check(
      route.milestones[i].km > route.milestones[i - 1].km,
      `${route.id} 里程碑 km 必须严格递增`,
    );
  }
  check(!!narratives[route.id], `${route.id} 缺少叙事段落`);
}

for (const encounter of TRAIL_ENCOUNTERS) {
  const route = routes.find((r) => r.id === encounter.routeId);
  check(!!route, `奇遇 ${encounter.id} 指向未知路线 ${encounter.routeId}`);
  check(
    encounter.milestoneIndex > 0 &&
      encounter.milestoneIndex < route.milestones.length,
    `奇遇 ${encounter.id} 的 milestoneIndex 越界`,
  );
}

mkdirSync(OUT_DIR, { recursive: true });

function emit(name, data) {
  const file = join(OUT_DIR, name);
  writeFileSync(file, `${JSON.stringify(data, null, 2)}\n`, 'utf8');
  return file;
}

const written = [
  emit('routes.json', routes),
  emit('encounters.json', {
    focusTags: DEFAULT_FOCUS_TAGS,
    encounters: TRAIL_ENCOUNTERS,
  }),
  emit('narrative_segments.json', { narratives }),
  emit('trail_landmarks.json', {
    landmarks: TRAIL_LANDMARKS,
    regionPresets: MAP_REGION_PRESETS,
    routeShortPlaceLabels: ROUTE_SHORT_PLACE_LABELS,
  }),
  emit('achievements.json', ACHIEVEMENTS),
];

console.log(
  `[export_web_data] ok: routes=${routes.length}, encounters=${TRAIL_ENCOUNTERS.length}, ` +
    `tags=${DEFAULT_FOCUS_TAGS.length}, narratives=${narrativeRoutes}/${narrativeSegments}, ` +
    `landmarks=${TRAIL_LANDMARKS.length}, presets=${MAP_REGION_PRESETS.length}, ` +
    `achievements=${ACHIEVEMENTS.length}`,
);
for (const file of written) {
  console.log(`  → ${file}`);
}