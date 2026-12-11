// 烘焙 GoMap 家族底图样式（gomap_light.json / gomap_dark.json）。
//
// 输入：assets/mapstyles/soft_light.json（OpenFreeMap 矢量样式骨架）
// 输出：assets/mapstyles/gomap_{light,dark}.json —— 运行期只新增
// trail-*/focus-* 图层，样式层调色在此脚本内完成（构建期）。
//
// 用法：node tools/bake_gomap_styles.js
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..', 'focustrail_flutter');
const SRC_PATH = path.join(ROOT, 'assets', 'mapstyles', 'soft_light.json');
const OUT_DIR = path.join(ROOT, 'assets', 'mapstyles');

// 路宽插值：zoom 10→0.7x, 12→1.3x, 13→1.9x, 14→major
const W = (base, major) => ['interpolate', ['linear'], ['zoom'],
  10, base * 0.7, 12, base * 1.3, 13, base * 1.9, 14, major];
const CLASS_WIDTH = {
  motorway: [3.2, 5], trunk_primary: [2.8, 4.5], secondary_tertiary: [2.2, 3.6],
  link: [1.6, 2.6], minor: [1.4, 2.2], service_track: [1.1, 1.6], path_pedestrian: [0.8, 1.2],
};
const MAIN_CLASSES = new Set(['motorway', 'trunk_primary', 'secondary_tertiary', 'motorway_link', 'link']);

// —— 家族调色板（GoMap / Apple Maps 式浅色 + 同家族深色） ——
const LIGHT = {
  bg: '#EFF3ED', wood: '#C4D8B4', grass: '#D0E1BF', park: '#C8DBB4', parkLine: '#B9CCA8',
  water: '#9FD0E6', sand: '#EBE6D5', building: '#E4E7DF', residential: '#E7EBE2',
  pitch: '#DDE7CD', cemetery: '#E0E8D8', amenity: '#EAF0E4',
  casing: '#BCCAAF', roadMain: '#FDFEFB', roadMinor: '#F7FAF2', roadServ: '#EFF4E9',
  rail: '#CFD5C6', label: '#5E6E5E', halo: '#EFF3ED',
  reliefOpacity: 0.45, reliefSat: 0.08,
  hillShadow: '#75855E', hillHighlight: '#EEF3E6', hillAccent: '#9DB28A',
};
const DARK = {
  bg: '#232220', wood: '#2C3226', grass: '#313728', park: '#2E3527', parkLine: '#3B4232',
  water: '#1F3B4D', sand: '#38332B', building: '#2B2A27', residential: '#282623',
  pitch: '#2E3629', cemetery: '#2F3327', amenity: '#2C2B28',
  casing: '#403D37', roadMain: '#57544C', roadMinor: '#3B3934', roadServ: '#34322E',
  rail: '#3B3934', label: '#9C998F', halo: '#232220',
  reliefOpacity: 0.35, reliefSat: -0.1,
  hillShadow: '#171613', hillHighlight: '#454C39', hillAccent: '#2F3528',
};

function bake(P, outName) {
  const src = JSON.parse(fs.readFileSync(SRC_PATH, 'utf8'));
  const FILL = {
    park: P.park, landcover_wood: P.wood, landcover_grass: P.grass,
    landcover_wetland: P.pitch, landcover_sand: P.sand,
    landuse_residential: P.residential, landuse_pitch: P.pitch, landuse_track: P.pitch,
    landuse_cemetery: P.cemetery, landuse_hospital: P.amenity, landuse_school: P.amenity,
    water: P.water, building: P.building,
  };
  const LINE = {
    park_outline: P.parkLine, waterway_tunnel: P.water, waterway_river: P.water,
    waterway_other: P.water,
    road_major_rail: P.rail, road_major_rail_hatching: P.rail,
    road_transit_rail: P.rail, road_transit_rail_hatching: P.rail,
  };
  for (const layer of src.layers) {
    const id = layer.id;
    const paint = layer.paint = layer.paint || {};
    if (id === 'background') { paint['background-color'] = P.bg; continue; }
    if (id.startsWith('natural_earth')) {
      paint['raster-opacity'] = P.reliefOpacity; paint['raster-saturation'] = P.reliefSat; continue;
    }
    if (FILL[id]) { paint['fill-color'] = FILL[id]; continue; }
    if (LINE[id]) { paint['line-color'] = LINE[id]; continue; }
    const m = id.match(/^(road|tunnel|bridge)_(.+?)(_casing)?$/);
    if (m && CLASS_WIDTH[m[2]]) {
      const [, , cls, isCasing] = m;
      const [base, major] = CLASS_WIDTH[cls];
      paint['line-width'] = W(isCasing ? major : base, isCasing ? major * 1.5 : major);
      paint['line-color'] = isCasing ? P.casing
        : MAIN_CLASSES.has(cls) ? P.roadMain
        : cls === 'path_pedestrian' ? P.roadServ : P.roadMinor;
      paint['line-opacity'] = 1; // soft_light 原路层 opacity 0.28，整体太淡
      continue;
    }
    if (layer.type === 'symbol') {
      paint['text-color'] = P.label;
      paint['text-halo-color'] = P.halo;
      paint['text-halo-width'] = 1;
    }
  }
  // 山体绿调晕渲：全 zoom（含近景 13–15）显示，非专注页也受益；
  // 专注页改用独立的 focus-hillshade 并隐藏本层（避免双层阴影叠加）。
  src.sources.dem = {
    type: 'raster-dem',
    tiles: ['https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png'],
    tileSize: 256, encoding: 'terrarium', maxzoom: 15,
  };
  const firstSymbolIdx = src.layers.findIndex(l => l.type === 'symbol');
  src.layers.splice(firstSymbolIdx, 0, {
    id: 'hillshade-gomap', type: 'hillshade', source: 'dem', maxzoom: 20,
    paint: {
      'hillshade-exaggeration': 0.4,
      'hillshade-shadow-color': P.hillShadow,
      'hillshade-highlight-color': P.hillHighlight,
      'hillshade-accent-color': P.hillAccent,
    },
  });
  src.metadata = {
    ...(src.metadata || {}),
    'focustrail:variant': 'gomap',
    'focustrail:source': 'OpenFreeMap (OpenMapTiles) · palette GoMap-like · based on soft_light',
  };
  fs.writeFileSync(path.join(OUT_DIR, outName), JSON.stringify(src, null, 1));
  console.log('baked', outName, 'layers:', src.layers.length);
}

bake(LIGHT, 'gomap_light.json');
bake(DARK, 'gomap_dark.json');
