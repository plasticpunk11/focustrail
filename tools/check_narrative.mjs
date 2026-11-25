import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const flutterRoot = path.join(root, 'focustrail_flutter');
const dataFile = path.join(
  flutterRoot,
  'assets',
  'data',
  'narrative_segments.json',
);

const BANNED_WORDS = [
  '专注',
  '效率',
  '工作',
  '任务',
  '学习',
  'KPI',
  'App',
  '记录',
  '生成',
  '治愈',
  '内耗',
  '成长',
  '原来',
  '才明白',
  '其实',
];

const REQUIRED_ROUTE_COUNT = 10;
const SEGMENTS_PER_ROUTE = 4;
const MIN_ITEMS = 2;
const MIN_SENSORY_LENGTH = 30;
const MAX_SENSORY_LENGTH = 140;

const errors = [];

if (!fs.existsSync(dataFile)) {
  console.error(`[narrative] 找不到叙事库：${dataFile}`);
  process.exit(1);
}

const raw = fs.readFileSync(dataFile, 'utf8');
let data;
try {
  data = JSON.parse(raw);
} catch (error) {
  console.error(`[narrative] JSON 解析失败：${error.message}`);
  process.exit(1);
}

const routes = data?.narratives;
if (!routes || typeof routes !== 'object') {
  console.error('[narrative] 缺少 narratives 对象');
  process.exit(1);
}

const routeIds = Object.keys(routes);
if (routeIds.length !== REQUIRED_ROUTE_COUNT) {
  errors.push(
    `路线数量为 ${routeIds.length}，期望 ${REQUIRED_ROUTE_COUNT}`,
  );
}

for (const routeId of routeIds) {
  const segments = routes[routeId];
  if (!Array.isArray(segments) || segments.length !== SEGMENTS_PER_ROUTE) {
    errors.push(`${routeId} 路段数量不是 ${SEGMENTS_PER_ROUTE}`);
    continue;
  }

  segments.forEach((segment, index) => {
    const where = `${routeId}[${index}]`;

    for (const field of [
      'journalTitles',
      'sensoryDetails',
      'reflectionHooks',
      'photoCaptions',
    ]) {
      const items = segment[field];
      if (!Array.isArray(items) || items.length < MIN_ITEMS) {
        errors.push(`${where}.${field} 至少需要 ${MIN_ITEMS} 条`);
        continue;
      }
      items.forEach((text, itemIndex) => {
        if (typeof text !== 'string' || text.trim().length === 0) {
          errors.push(`${where}.${field}[${itemIndex}] 为空`);
        }
      });
    }

    if (typeof segment.placeLabel !== 'string' || !segment.placeLabel.trim()) {
      errors.push(`${where}.placeLabel 为空`);
    }
    if (
      !Array.isArray(segment.weatherPool) ||
      segment.weatherPool.length === 0
    ) {
      errors.push(`${where}.weatherPool 为空`);
    }

    if (typeof segment.photoUrl !== 'string' || !segment.photoUrl) {
      errors.push(`${where}.photoUrl 为空`);
    } else {
      const imagePath = path.join(flutterRoot, segment.photoUrl);
      if (!fs.existsSync(imagePath)) {
        errors.push(`${where}.photoUrl 指向不存在的图片：${segment.photoUrl}`);
      }
    }

    (segment.sensoryDetails ?? []).forEach((text, itemIndex) => {
      const length = text.trim().length;
      if (length < MIN_SENSORY_LENGTH || length > MAX_SENSORY_LENGTH) {
        errors.push(
          `${where}.sensoryDetails[${itemIndex}] 长度 ${length}，` +
            `期望 ${MIN_SENSORY_LENGTH}–${MAX_SENSORY_LENGTH}`,
        );
      }
    });

    const texts = [
      segment.placeLabel,
      ...(segment.journalTitles ?? []),
      ...(segment.sensoryDetails ?? []),
      ...(segment.reflectionHooks ?? []),
      ...(segment.photoCaptions ?? []),
    ];
    for (const text of texts) {
      if (typeof text !== 'string') continue;
      for (const word of BANNED_WORDS) {
        if (text.includes(word)) {
          errors.push(`${where} 命中禁用词「${word}」：${text}`);
        }
      }
    }
  });
}

if (errors.length > 0) {
  console.error(`[narrative] 发现 ${errors.length} 个问题：`);
  for (const error of errors) {
    console.error(` - ${error}`);
  }
  process.exit(1);
}

console.log(
  `[narrative] 通过：${routeIds.length} 条路线，` +
    `${routeIds.length * SEGMENTS_PER_ROUTE} 个路段，禁用词 0 命中。`,
);