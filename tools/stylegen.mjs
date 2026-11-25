#!/usr/bin/env node
/**
 * FocusTrail 构建期地图样式生成器。
 *
 * 输入：OpenFreeMap Liberty 样式（一次拉取后缓存到 tools/.cache/liberty.json）
 * 输出：focustrail_flutter/assets/mapstyles/{soft,nav}_{dark,light}.json
 *
 * 规则来源：docs/flutter-migration-plan.md 附录 C.8
 * - soft_*：探索/详情/档案/回放。隐藏 POI / 道路名 / 建筑 extrusion，圆角道路，低饱和。
 * - nav_*：专注页。保留 POI / 道路名 / 地名，开启建筑 extrusion，供运行期 setLight。
 *
 * 运行：node tools/stylegen.mjs [--refresh]
 * 说明：构建期决定尽量多的层属性，运行期只改 trail-* / focus-* / hiker-*。
 */

import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const CACHE = join(ROOT, 'tools', '.cache', 'liberty.json');
const OUT_DIR = join(ROOT, 'focustrail_flutter', 'assets', 'mapstyles');
const LIBERTY_URL = 'https://tiles.openfreemap.org/styles/liberty';

const PALETTES = {
  soft_dark: {
    bg: '#0a0a0b',
    water: '#0e161d',
    waterLine: '#101b24',
    park: '#111a15',
    parkLine: '#17211b',
    wood: '#101811',
    grass: '#111810',
    ice: '#12171b',
    sand: '#171512',
    wetland: '#0f1515',
    landuse: '#141416',
    residential: '#111114',
    building: '#141417',
    building3d: '#181b20',
    road: '#34343c',
    roadMinor: '#2a2a31',
    roadPath: '#232329',
    roadCasing: '#1d1d23',
    rail: '#232329',
    boundary: '#26262c',
    label: '#9a9aa2',
    labelMuted: '#6e6e76',
    roadLabel: '#7c7c84',
    poiLabel: '#8c8c94',
    halo: '#0a0a0b',
    rasterSaturation: -0.2,
    rasterBrightness: -0.12,
    roadOpacity: 0.42,
    casingOpacity: 0.55,
    rasterOpacity: 0.38,
  },
  soft_light: {
    bg: '#f6f6f4',
    water: '#dfe7ea',
    waterLine: '#cfdbe0',
    park: '#e3eadf',
    parkLine: '#d2ddcd',
    wood: '#dfe8da',
    grass: '#e6eede',
    ice: '#e8eef1',
    sand: '#efe9df',
    wetland: '#dde7e3',
    landuse: '#ecece8',
    residential: '#ecece9',
    building: '#e6e6e1',
    building3d: '#e2e2dd',
    road: '#ffffff',
    roadMinor: '#f4f4f1',
    roadPath: '#e9e9e5',
    roadCasing: '#dcdcd8',
    rail: '#dedad3',
    boundary: '#d9d9d4',
    label: '#5c5c62',
    labelMuted: '#8c8c94',
    roadLabel: '#7a7a82',
    poiLabel: '#6e6e76',
    halo: '#f6f6f4',
    rasterSaturation: -0.12,
    rasterBrightness: 0.04,
    roadOpacity: 0.28,
    casingOpacity: 0.45,
    rasterOpacity: 0.35,
  },
  nav_dark: {
    bg: '#07090c',
    water: '#0b1721',
    waterLine: '#0c1a26',
    park: '#0d1a13',
    parkLine: '#12201a',
    wood: '#0b1310',
    grass: '#0d1510',
    ice: '#101821',
    sand: '#131210',
    wetland: '#0b1414',
    landuse: '#0c0f12',
    residential: '#0d1013',
    building: '#20252e',
    building3d: '#2d3643',
    road: '#4b5360',
    roadMinor: '#3a414b',
    roadPath: '#333a43',
    roadCasing: '#272c34',
    rail: '#2a2f37',
    boundary: '#2a2f36',
    label: '#d7dee7',
    labelMuted: '#8b96a3',
    roadLabel: '#9aa4b0',
    poiLabel: '#b7c0ca',
    halo: '#07090c',
    rasterSaturation: -0.35,
    rasterBrightness: -0.25,
    roadOpacity: 0.95,
    casingOpacity: 0.85,
    rasterOpacity: 0.45,
  },
  nav_light: {
    bg: '#f2f4f6',
    water: '#cfe0ea',
    waterLine: '#bfd3e0',
    park: '#dbe8d8',
    parkLine: '#c9dac5',
    wood: '#d7e4d2',
    grass: '#deead9',
    ice: '#e4ebf0',
    sand: '#ece6da',
    wetland: '#d5e2dc',
    landuse: '#e9ecef',
    residential: '#e9ecef',
    building: '#e2e6ec',
    building3d: '#d2d8e0',
    road: '#ffffff',
    roadMinor: '#f0f2f4',
    roadPath: '#e4e8ec',
    roadCasing: '#c9ced6',
    rail: '#d5d9df',
    boundary: '#c9ced6',
    label: '#39424c',
    labelMuted: '#6c7682',
    roadLabel: '#5c6672',
    poiLabel: '#4e5864',
    halo: '#f2f4f6',
    rasterSaturation: -0.18,
    rasterBrightness: 0.02,
    roadOpacity: 0.92,
    casingOpacity: 0.8,
    rasterOpacity: 0.4,
  },
};

const HIDDEN_COMMON = new Set([
  'aeroway_fill',
  'aeroway_runway',
  'aeroway_taxiway',
  'airport',
  'boundary_disputed',
  'road_one_way_arrow',
  'road_one_way_arrow_opposite',
  'highway-shield-non-us',
  'highway-shield-us-interstate',
  'road_shield_us',
]);

const HIDDEN_SOFT = new Set([
  'building-3d',
  'label_village',
  'label_other',
  'label_state',
]);

const LANDCOVER_COLORS = {
  landcover_wood: 'wood',
  landcover_grass: 'grass',
  landcover_ice: 'ice',
  landcover_sand: 'sand',
  landcover_wetland: 'wetland',
};

function clone(value) {
  return JSON.parse(JSON.stringify(value));
}

function isLineLayer(layer) {
  return layer.type === 'line';
}

function isTransportLayer(layer) {
  return layer['source-layer'] === 'transportation';
}

function isCasing(id) {
  return id.includes('casing');
}

function isRail(id) {
  return id.includes('rail');
}

function isPath(id) {
  return id.includes('path') || id.includes('pedestrian') || id.includes('track');
}

function isRoadLabel(id) {
  return id.startsWith('highway-') || id.startsWith('road_shield') || id.includes('shield');
}

function isPoi(layer) {
  return layer.id.startsWith('poi_') || layer['source-layer'] === 'poi';
}

function isPlaceLabel(layer) {
  return layer['source-layer'] === 'place';
}

function variantName(id) {
  return id.startsWith('nav_') ? 'nav' : 'soft';
}

function isNav(id) {
  return variantName(id) === 'nav';
}

function applyPalette(layer, palette, nav) {
  const id = layer.id;
  const paint = layer.paint ?? {};
  layer.paint = paint;

  if (layer.type === 'background') {
    paint['background-color'] = palette.bg;
    return;
  }

  if (layer.type === 'raster') {
    paint['raster-saturation'] = palette.rasterSaturation;
    paint['raster-brightness-min'] = 0;
    paint['raster-brightness-max'] = 1;
    paint['raster-contrast'] = nav ? 0.08 : -0.02;
    paint['raster-opacity'] = palette.rasterOpacity;
    if (nav) {
      // 专注页的低缩放底图保留一点地形起伏，但不要抢轨迹的视觉层级。
      paint['raster-brightness-min'] = 0.05;
      paint['raster-brightness-max'] = 0.9;
    }
    return;
  }

  if (id === 'water') {
    paint['fill-color'] = palette.water;
    paint['fill-outline-color'] = palette.water;
    return;
  }

  if (id === 'park' || id === 'landuse_pitch' || id === 'landuse_track') {
    paint['fill-color'] = palette.park;
    paint['fill-opacity'] = nav ? 0.45 : 0.4;
    paint['fill-outline-color'] = palette.parkLine;
    return;
  }

  if (id === 'park_outline') {
    paint['line-color'] = palette.parkLine;
    paint['line-opacity'] = nav ? 0.35 : 0.25;
    return;
  }

  if (LANDCOVER_COLORS[id]) {
    paint['fill-color'] = palette[LANDCOVER_COLORS[id]];
    paint['fill-opacity'] = nav ? 0.5 : 0.45;
    return;
  }

  if (id.startsWith('landuse_')) {
    paint['fill-color'] = id === 'landuse_residential' ? palette.residential : palette.landuse;
    paint['fill-opacity'] = nav ? 0.35 : 0.3;
    return;
  }

  if (id.startsWith('waterway_') && isLineLayer(layer)) {
    paint['line-color'] = palette.waterLine;
    paint['line-opacity'] = nav ? 0.75 : 0.5;
    layer.layout = { ...(layer.layout ?? {}), 'line-cap': 'round', 'line-join': 'round' };
    return;
  }

  if (layer.type === 'fill' && layer['source-layer'] === 'building') {
    paint['fill-color'] = palette.building;
    paint['fill-outline-color'] = palette.building;
    paint['fill-opacity'] = nav ? 0.35 : 0.55;
    return;
  }

  if (layer.type === 'fill-extrusion') {
    // 专注页相机按路线长度取 12.4–14.0（Web 固定 13.8），
    // 因此把 3D 建筑下探到 zoom 12，避免长路线看不到 extrusion。
    if (nav) layer.minzoom = 12;
    paint['fill-extrusion-color'] = palette.building3d;
    paint['fill-extrusion-opacity'] = 0.9;
    paint['fill-extrusion-height'] = ['coalesce', ['get', 'render_height'], 18];
    paint['fill-extrusion-base'] = ['coalesce', ['get', 'render_min_height'], 0];
    return;
  }

  if (id.startsWith('boundary')) {
    paint['line-color'] = palette.boundary;
    paint['line-opacity'] = nav ? 0.5 : 0.35;
    return;
  }

  if (isTransportLayer(layer) && isLineLayer(layer)) {
    layer.layout = { ...(layer.layout ?? {}), 'line-cap': 'round', 'line-join': 'round' };
    if (isCasing(id)) {
      paint['line-color'] = palette.roadCasing;
      paint['line-opacity'] = palette.casingOpacity;
    } else if (isRail(id)) {
      paint['line-color'] = palette.rail;
      paint['line-opacity'] = nav ? 0.55 : 0.3;
    } else if (isPath(id)) {
      paint['line-color'] = palette.roadPath;
      paint['line-opacity'] = nav ? 0.7 : 0.25;
    } else if (id.includes('minor') || id.includes('service') || id.includes('link')) {
      paint['line-color'] = palette.roadMinor;
      paint['line-opacity'] = palette.roadOpacity;
    } else {
      paint['line-color'] = palette.road;
      paint['line-opacity'] = palette.roadOpacity;
    }
    return;
  }

  if (layer.type === 'symbol') {
    if (layer['source-layer'] === 'transportation_name' || isRoadLabel(id)) {
      paint['text-color'] = palette.roadLabel;
    } else if (isPoi(layer)) {
      paint['text-color'] = palette.poiLabel;
    } else if (isPlaceLabel(layer)) {
      paint['text-color'] = palette.label;
    } else {
      paint['text-color'] = palette.labelMuted;
    }
    paint['text-halo-color'] = palette.halo;
    paint['text-halo-width'] = 1.2;
    paint['text-halo-blur'] = 0.4;
  }
}

function filterLayers(layers, nav) {
  return layers.filter((layer) => {
    if (HIDDEN_COMMON.has(layer.id)) return false;
    if (!nav) {
      if (HIDDEN_SOFT.has(layer.id)) return false;
      if (isPoi(layer)) return false;
      if (layer['source-layer'] === 'transportation_name') return false;
      if (isRoadLabel(layer.id)) return false;
    }
    return true;
  });
}

function buildStyle(base, palette, nav) {
  const style = clone(base);
  style.layers = filterLayers(style.layers, nav).map((layer) => {
    applyPalette(layer, palette, nav);
    return layer;
  });
  style.metadata = {
    'focustrail:variant': nav ? 'nav' : 'soft',
    'focustrail:source': 'OpenFreeMap Liberty (derived)',
  };
  return style;
}

function assert(condition, message) {
  if (!condition) throw new Error(`[stylegen] ${message}`);
}

function verify(style, id, nav) {
  const layerIds = new Set(style.layers.map((layer) => layer.id));
  const sourceIds = new Set(Object.keys(style.sources ?? {}));
  const paintPrefix = {
    background: ['background-'],
    fill: ['fill-'],
    line: ['line-'],
    symbol: ['text-', 'icon-'],
    raster: ['raster-'],
    'fill-extrusion': ['fill-extrusion-'],
    circle: ['circle-'],
    heatmap: ['heatmap-'],
  };
  assert(layerIds.has('background'), `${id}: background layer missing`);
  assert(layerIds.has('water'), `${id}: water layer missing`);
  assert(layerIds.has('park'), `${id}: park layer missing`);
  assert(layerIds.has('label_city'), `${id}: label_city layer missing`);
  assert(layerIds.has('building-3d') === nav, `${id}: building-3d visibility wrong`);
  if (nav) {
    assert([...layerIds].some((layerId) => layerId.startsWith('poi_')), `${id}: nav POI layers missing`);
    assert(layerIds.has('highway-name-major'), `${id}: nav road labels missing`);
  } else {
    assert(![...layerIds].some((layerId) => layerId.startsWith('poi_')), `${id}: soft POI layers should be hidden`);
    assert(!layerIds.has('highway-name-major'), `${id}: soft road labels should be hidden`);
    assert(!layerIds.has('building-3d'), `${id}: soft extrusion should be disabled`);
  }
  for (const layer of style.layers) {
    assert(typeof layer.id === 'string' && layer.id.length > 0, `${id}: layer without id`);
    if (layer.type !== 'background') {
      assert(sourceIds.has(layer.source), `${id}: layer ${layer.id} references missing source ${layer.source}`);
    }
    const prefixes = paintPrefix[layer.type];
    assert(prefixes, `${id}: unsupported layer type ${layer.type}`);
    for (const [key, value] of Object.entries(layer.paint ?? {})) {
      const valid = prefixes.some((prefix) => key.startsWith(prefix));
      assert(valid, `${id}: layer ${layer.id} (${layer.type}) has invalid paint property ${key}=${JSON.stringify(value)}`);
    }
    for (const key of Object.keys(layer.layout ?? {})) {
      if (layer.type === 'line') {
        assert(key.startsWith('line-'), `${id}: line layer ${layer.id} has invalid layout property ${key}`);
      }
    }
    if (isTransportLayer(layer) && layer.type === 'line') {
      assert(layer.layout?.['line-cap'] === 'round', `${id}: ${layer.id} line-cap must be round`);
      assert(layer.layout?.['line-join'] === 'round', `${id}: ${layer.id} line-join must be round`);
    }
  }
  const background = style.layers.find((layer) => layer.id === 'background');
  assert(background.paint['background-color'].startsWith('#'), `${id}: background color invalid`);
}

async function loadLiberty(refresh) {
  if (!refresh && existsSync(CACHE)) {
    return JSON.parse(await readFile(CACHE, 'utf8'));
  }
  const response = await fetch(LIBERTY_URL);
  if (!response.ok) {
    throw new Error(`[stylegen] failed to fetch Liberty: ${response.status} ${response.statusText}`);
  }
  const json = await response.json();
  await mkdir(dirname(CACHE), { recursive: true });
  await writeFile(CACHE, JSON.stringify(json), 'utf8');
  return json;
}

async function main() {
  const refresh = process.argv.includes('--refresh');
  const liberty = await loadLiberty(refresh);
  assert(liberty.version === 8, 'Liberty style version must be 8');
  assert(Array.isArray(liberty.layers) && liberty.layers.length > 50, 'Liberty layers missing');

  await mkdir(OUT_DIR, { recursive: true });
  for (const [id, palette] of Object.entries(PALETTES)) {
    const nav = isNav(id);
    const style = buildStyle(liberty, palette, nav);
    verify(style, id, nav);
    const file = join(OUT_DIR, `${id}.json`);
    await writeFile(file, `${JSON.stringify(style, null, 2)}\n`, 'utf8');
    const poi = style.layers.filter((layer) => layer.id.startsWith('poi_')).length;
    console.log(
      `[stylegen] ${id.padEnd(10)} layers=${String(style.layers.length).padStart(3)} poi=${String(poi).padStart(2)} -> ${file}`
    );
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});