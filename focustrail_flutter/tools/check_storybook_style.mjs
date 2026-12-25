#!/usr/bin/env node
/**
 * Storybook 2D 样式结构 parity 校验。
 *
 * 断言 `assets/mapstyles/storybook_light.json`：
 * 1. 与 `tools/storybook_style.mjs` 逐字节同源（防手改资产）；
 * 2. 43 个图层的 id / 顺序 / 类型 / source / source-layer 与参考
 *    `buildStorybookMapStyle('ne2')` 清单一致；
 * 3. 关键配色（羊皮纸底、海色、海岸晕、路线暖橙、白国界）为约定值；
 * 4. 不含 sprite / DEM / terrain / hillshade（参考形态）。
 *
 * 可选：`--reference <mapPalette.ts 路径>` 时额外与参考源码比对
 * 图层 id 清单与 MAP_PALETTE 色值。
 *
 * 用法：node tools/check_storybook_style.mjs [--reference <path>]
 */
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  buildStorybookStyle,
  STORYBOOK_LAYER_ORDER,
  STORYBOOK_LABEL_LAYERS,
  STORYBOOK_NE2_TILES,
  STORYBOOK_PALETTE,
  STORYBOOK_VARIANT,
} from './storybook_style.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const assetPath = resolve(here, '../assets/mapstyles/storybook_light.json');

const failures = [];
function check(condition, message) {
  if (!condition) failures.push(message);
}

const raw = readFileSync(assetPath, 'utf8');
const style = JSON.parse(raw);

// 1. 与代码同源
const expected = buildStorybookStyle();
check(
  JSON.stringify(style) === JSON.stringify(expected),
  '资产与 tools/storybook_style.mjs 不一致：请运行 node tools/port_storybook_style.mjs',
);

// 2. 结构
const layers = style.layers ?? [];
check(layers.length === 43, `图层数应为 43，实际 ${layers.length}`);
const ids = layers.map((layer) => layer.id);
check(
  JSON.stringify(ids) === JSON.stringify(STORYBOOK_LAYER_ORDER),
  `图层 id/顺序与清单不一致：\n  expected ${STORYBOOK_LAYER_ORDER.join(',')}\n  actual   ${ids.join(',')}`,
);

const expectedTypes = {
  background: 'background',
  'ne2-terrain-underlay': 'raster',
  'park-outline': 'line',
  'waterway-line': 'line',
  'water-coastal-halo': 'line',
  'water-fill': 'fill',
  'building-footprint': 'fill',
  'boundary-country': 'line',
};
for (const layer of layers) {
  if (layer.id.startsWith('label-')) {
    check(layer.type === 'symbol', `${layer.id} 应为 symbol`);
    check(
      layer.source === 'openmaptiles',
      `${layer.id} 应来自 openmaptiles`,
    );
  }
  const pinned = expectedTypes[layer.id];
  if (pinned) check(layer.type === pinned, `${layer.id} 应为 ${pinned}`);
  if (layer.type !== 'background') {
    check(
      typeof layer.source === 'string' && style.sources[layer.source],
      `${layer.id} 的 source 未定义`,
    );
    check(
      typeof layer['source-layer'] === 'string' || layer.type === 'raster',
      `${layer.id} 缺少 source-layer`,
    );
  }
}

// 3. 关键配色
const byId = new Map(layers.map((layer) => [layer.id, layer]));
check(
  byId.get('background')?.paint?.['background-color'] === STORYBOOK_PALETTE.landBaseNe2,
  'background 应为羊皮纸 #eee4cd',
);
check(
  byId.get('water-fill')?.paint?.['fill-color']?.[3] === 6 &&
    byId.get('water-fill')?.paint?.['fill-color']?.[4] ===
      STORYBOOK_PALETTE.oceanNe2,
  'water-fill 低 zoom 应为 #69c2e0',
);
check(
  byId.get('water-coastal-halo')?.paint?.['line-color'] ===
    STORYBOOK_PALETTE.coastalHaloNe2,
  '海岸晕应为 #e3f5f7',
);
check(
  byId.get('boundary-country')?.paint?.['line-color'] ===
    STORYBOOK_PALETTE.borderCountry,
  '国界应为白色',
);
const ne2Opacity = byId.get('ne2-terrain-underlay')?.paint?.['raster-opacity'];
check(
  Array.isArray(ne2Opacity) &&
    ne2Opacity[3] === 5 &&
    ne2Opacity[4] === 0.92 &&
    ne2Opacity[9] === 14 &&
    ne2Opacity[10] === 0.14,
  'NE2 浮雕衰减应为 5→0.92 / 14→0.14',
);

// 4. 参考形态约束
check(style.sprite === undefined, 'Storybook 不应包含 sprite');
check(
  !Object.values(style.sources).some(
    (source) =>
      source.type === 'raster-dem' ||
      source.type === 'geojson' ||
      String(source.tiles ?? '').includes('terrarium'),
  ),
  'Storybook 不应包含 DEM / geojson 源',
);
check(
  style.sources.ne2relief?.tiles?.[0] === STORYBOOK_NE2_TILES,
  'NE2 源地址与约定不一致',
);
check(style.glyphs?.includes('tiles.openfreemap.org/fonts'), 'glyphs 应走 OpenFreeMap');
check(style.terrain === undefined, 'Storybook 不应启用 terrain');
check(
  style.metadata?.['focustrail:variant'] === STORYBOOK_VARIANT,
  'metadata.focustrail:variant 应为 storybook',
);
check(
  JSON.stringify(style.metadata?.['focustrail:label-layers']) ===
    JSON.stringify(STORYBOOK_LABEL_LAYERS),
  'label 图层组元数据与样式不一致',
);

// 5. 可选：与参考源码比对
const refIndex = process.argv.indexOf('--reference');
if (refIndex !== -1) {
  const refPath = process.argv[refIndex + 1];
  if (!refPath) {
    failures.push('--reference 需要一个 mapPalette.ts 路径');
  } else {
    const src = readFileSync(refPath, 'utf8');
    const refIds = [...src.matchAll(/\bid:\s*'([a-z0-9-]+)'/g)].map((m) => m[1]);
    check(
      JSON.stringify(refIds) === JSON.stringify(STORYBOOK_LAYER_ORDER),
      `参考图层清单不一致：\n  ref      ${refIds.join(',')}\n  expected ${STORYBOOK_LAYER_ORDER.join(',')}`,
    );
    for (const key of [
      'landBaseNe2',
      'oceanNe2',
      'coastalHaloNe2',
      'borderCountry',
      'routePrimary',
      'routeGlow',
      'routeInactive',
    ]) {
      const match = src.match(new RegExp(`${key}:\\s*'([^']+)'`));
      check(
        match && match[1] === STORYBOOK_PALETTE[key],
        `参考色 ${key} 不一致：ref=${match?.[1]} local=${STORYBOOK_PALETTE[key]}`,
      );
    }
    console.log(`[storybook] reference checked: ${refPath}`);
  }
}

if (failures.length > 0) {
  console.error(`[storybook] FAIL · ${failures.length} 项`);
  for (const failure of failures) console.error(`  - ${failure}`);
  process.exit(1);
}

console.log(
  `[storybook] OK · 43 layers · ${Object.keys(style.sources).length} sources · ` +
    `${STORYBOOK_LABEL_LAYERS.length} label layers`,
);
