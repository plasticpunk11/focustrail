/**
 * Storybook 2D 样式（全 App 亮色底图）的唯一真源。
 *
 * 直移植自参考项目 `src/globe/mapPalette.ts` 的
 * `buildStorybookMapStyle('ne2', ...)`：43 个图层的 id、顺序、类型、
 * source-layer、关键 paint 表达式与参考逐项一致。
 * 依据见 `docs/explore-2d-storybook-handoff-plan.md` §4.1。
 *
 * 与参考的差异（有意为之）：
 * - 矢量源改用 TileJSON url（`tiles.openfreemap.org/planet`），与现有
 *   `gomap_light.json` 一致；数据同源 OpenMapTiles；
 * - NE2 浮雕改用 OpenFreeMap `natural_earth/ne2sr`（与参考 klokantech
 *   瓦片逐像素一致，见 A7 报告）；
 * - 不引入 sprite / DEM / terrain / hillshade（专注页地形增强由
 *   `focus_extras.dart` 运行时装配）。
 *
 * 用法：
 *   node tools/port_storybook_style.mjs     # 重新生成 assets/mapstyles/storybook_light.json
 *   node tools/check_storybook_style.mjs    # 结构 parity 校验
 */

export const STORYBOOK_VARIANT = 'storybook';

export const STORYBOOK_ATTRIBUTION =
  'OpenFreeMap © OpenMapTiles · Data from OpenStreetMap · Natural Earth II (CC0)';

export const STORYBOOK_GLYPHS_URL =
  'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf';

export const STORYBOOK_NE2_TILES =
  'https://tiles.openfreemap.org/natural_earth/ne2sr/{z}/{x}/{y}.png';

export const STORYBOOK_VECTOR_URL = 'https://tiles.openfreemap.org/planet';

/** 参考 `MAP_PALETTE` 的地图配色子集（2D 侧用到的全部色值）。 */
export const STORYBOOK_PALETTE = {
  oceanNe2: '#69c2e0',
  oceanNe2Deep: '#60badb',
  coastalHaloNe2: '#e3f5f7',
  riverBlue: '#5ab5d6',
  landBaseNe2: '#eee4cd',
  wood: '#52a148',
  forestSoft: '#66b057',
  grass: '#83cc5f',
  farmland: '#bfd979',
  sand: '#eee0ab',
  wetland: '#7ec29f',
  rock: '#bda78c',
  ice: '#f3f8fa',
  parkFill: 'rgba(92, 174, 78, 0.30)',
  parkOutline: 'rgba(66, 138, 58, 0.34)',
  residential: '#e3d3ae',
  commercial: '#dac8a2',
  industrial: '#d4c3a3',
  recreation: '#96cf78',
  buildingFillNe2: '#dfd2b8',
  buildingOutlineNe2: '#c9b799',
  railLine: '#9b8d79',
  motorwayCasing: '#d99a4a',
  motorwayFill: '#f5cd7a',
  trunkCasing: '#d9ad68',
  trunkFill: '#f9dfa2',
  primaryCasing: '#d4bfa0',
  primaryFill: '#fcf7ea',
  secondaryCasing: '#d6c7ae',
  secondaryFill: '#faf5e8',
  minorLine: '#f6f1e6',
  minorCasing: '#dfd3be',
  trailPath: '#b87a46',
  aerowayFill: '#e6dcc8',
  aerowayLine: '#cabaa0',
  borderCountry: '#ffffff',
  borderCountryHalo: 'rgba(62, 78, 92, 0.28)',
  borderRegion: 'rgba(110, 98, 82, 0.34)',
  labelInk: '#2f3d48',
  labelMuted: '#586975',
  labelWater: '#216583',
  labelPeak: '#5b4c3b',
  labelCountryInk: '#3a4954',
  labelHalo: 'rgba(255, 253, 246, 0.92)',
  labelWaterHalo: 'rgba(232, 247, 249, 0.88)',
  routePrimary: '#f28b30',
  routeGlow: '#ffcf73',
  routeInactive: '#d99b66',
};

/** 绘制顺序即图层顺序；parity 脚本按此清单逐项断言。 */
export const STORYBOOK_LAYER_ORDER = [
  'background',
  'ne2-terrain-underlay',
  'landcover-wood',
  'landcover-grass',
  'landcover-farmland',
  'landcover-sand',
  'landcover-wetland',
  'landcover-rock',
  'landcover-ice',
  'park-fill',
  'park-outline',
  'landuse-residential',
  'landuse-commercial',
  'landuse-industrial',
  'landuse-recreation',
  'aeroway-area',
  'aeroway-runway',
  'waterway-line',
  'water-coastal-halo',
  'water-fill',
  'building-footprint',
  'road-path',
  'road-minor-casing',
  'road-minor',
  'road-secondary-casing',
  'road-secondary',
  'road-primary-casing',
  'road-primary',
  'road-trunk-casing',
  'road-trunk',
  'road-motorway-casing',
  'road-motorway',
  'road-rail',
  'boundary-region',
  'boundary-country-halo',
  'boundary-country',
  'label-water',
  'label-mountain-peak',
  'label-road',
  'label-place-minor',
  'label-place-town',
  'label-place-city',
  'label-place-country',
];

/** symbol 图层（3D→2D 交接时按组淡入，避免与地球标签双影）。 */
export const STORYBOOK_LABEL_LAYERS = STORYBOOK_LAYER_ORDER.filter((id) =>
  id.startsWith('label-'),
);

/**
 * 底图地名语言/字形优先级（OpenMapTiles / OpenFreeMap 字段）。
 *
 * 数据源字段本身并不保证单字形：`name:zh` 在大陆是简体、在中国台湾/中国香港/
 * 中国澳门多为繁体，且部分要素直接把两种写法并成一个字符串
 * （如 `東京都/东京都`、`横滨市 / 橫濱市`、`橄榄门/橄欖門`）。
 * 因此按 App locale 选择首选字段，并对易含并列双名的字段做斜杠截断。
 *
 * 每项为 [字段名, cleanSlash]：cleanSlash=true 时仅保留 `/` 前第一段。
 * 该表与 `lib/shared/map/map_label_localization.dart` 是同一契约（单测校验）。
 */
export const MAP_LABEL_NAME_FIELDS = {
  zh: [
    ['name:zh-Hans', true],
    ['name:zh', true],
    ['name:zh-Hant', true],
    ['name', false],
    ['name:en', false],
  ],
  zh_Hant: [
    ['name:zh-Hant', true],
    ['name:zh', true],
    ['name:zh-Hans', true],
    ['name', false],
    ['name:en', false],
  ],
  en: [
    ['name:en', false],
    ['name_en', false],
    ['name:latin', true],
    ['name', false],
  ],
  ja: [
    ['name:ja', true],
    ['name:ja-Hira', true],
    ['name', false],
    ['name:en', false],
  ],
};

/** 字段存在时截断 `A / B` 或 `A/B` 并列双名，只保留第一段；缺失返回 null 让 coalesce 继续。 */
export function buildCleanNameField(field) {
  const value = ['get', field];
  return [
    'case',
    ['has', field],
    [
      'case',
      ['==', ['index-of', ' / ', value], -1],
      [
        'case',
        ['==', ['index-of', '/', value], -1],
        value,
        ['slice', value, 0, ['index-of', '/', value]],
      ],
      ['slice', value, 0, ['index-of', ' / ', value]],
    ],
    null,
  ];
}

export function buildMapLabelNameExpression(locale = 'zh') {
  const fields = MAP_LABEL_NAME_FIELDS[locale] ?? MAP_LABEL_NAME_FIELDS.zh;
  return [
    'coalesce',
    ...fields.map(([field, clean]) =>
      clean ? buildCleanNameField(field) : ['get', field],
    ),
  ];
}

/** 生成的静态样式语言变体（默认基线为 zh）。 */
export const STORYBOOK_LOCALE_VARIANTS = ['zh', 'zh_Hant', 'en', 'ja'];

const roadFilter = (classes) => [
  'in',
  ['get', 'class'],
  ['literal', classes],
];

const roundCap = { 'line-cap': 'round', 'line-join': 'round' };

function roadLayer(id, extra) {
  return {
    id,
    type: 'line',
    source: 'openmaptiles',
    'source-layer': 'transportation',
    ...extra,
    layout: roundCap,
  };
}

export function buildStorybookStyle(locale = 'zh') {
  const P = STORYBOOK_PALETTE;
  const preferredName = buildMapLabelNameExpression(locale);

  return {
    version: 8,
    name: '山海绘卷 · 自然彩绘 2D',
    glyphs: STORYBOOK_GLYPHS_URL,
    metadata: {
      'focustrail:variant': STORYBOOK_VARIANT,
      'focustrail:locale': locale,
      'focustrail:source':
        'Ported from reference buildStorybookMapStyle(ne2) · OpenFreeMap (OpenMapTiles) · Natural Earth II (CC0)',
      'focustrail:label-layers': STORYBOOK_LABEL_LAYERS,
      'focustrail:attribution': STORYBOOK_ATTRIBUTION,
    },
    sources: {
      openmaptiles: {
        type: 'vector',
        url: STORYBOOK_VECTOR_URL,
      },
      ne2relief: {
        type: 'raster',
        tiles: [STORYBOOK_NE2_TILES],
        tileSize: 256,
        minzoom: 0,
        maxzoom: 6,
        attribution: 'Natural Earth II (CC0)',
      },
    },
    layers: [
      // 1. 羊皮纸陆地基底
      {
        id: 'background',
        type: 'background',
        paint: { 'background-color': P.landBaseNe2 },
      },
      // 2. NE2 手绘浮雕底纹（主导纹理，随 zoom 衰减）
      {
        id: 'ne2-terrain-underlay',
        type: 'raster',
        source: 'ne2relief',
        paint: {
          'raster-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            5, 0.92,
            8.5, 0.68,
            11.5, 0.36,
            14, 0.14,
          ],
          'raster-saturation': 0.36,
          'raster-contrast': 0.12,
          'raster-brightness-min': 0.08,
          'raster-brightness-max': 0.96,
        },
      },
      // 3. 生物群系填色（7 层）
      {
        id: 'landcover-wood',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['wood', 'forest']]],
        paint: {
          'fill-color': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6, P.forestSoft,
            12, P.wood,
          ],
          'fill-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6, 0.34,
            10, 0.56,
            13, 0.72,
          ],
        },
      },
      {
        id: 'landcover-grass',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['grass', 'meadow']]],
        paint: {
          'fill-color': P.grass,
          'fill-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6, 0.28,
            10, 0.5,
            13, 0.66,
          ],
        },
      },
      {
        id: 'landcover-farmland',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['farmland', 'crop']]],
        paint: {
          'fill-color': P.farmland,
          'fill-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            7, 0.25,
            11, 0.48,
            13, 0.62,
          ],
        },
      },
      {
        id: 'landcover-sand',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['sand', 'desert', 'bare']]],
        paint: { 'fill-color': P.sand, 'fill-opacity': 0.52 },
      },
      {
        id: 'landcover-wetland',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['==', ['get', 'class'], 'wetland'],
        paint: { 'fill-color': P.wetland, 'fill-opacity': 0.46 },
      },
      {
        id: 'landcover-rock',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['rock', 'scree']]],
        paint: { 'fill-color': P.rock, 'fill-opacity': 0.48 },
      },
      {
        id: 'landcover-ice',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['ice', 'glacier']]],
        paint: { 'fill-color': P.ice, 'fill-opacity': 0.9 },
      },
      // 4. 国家公园与保护区
      {
        id: 'park-fill',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'park',
        paint: {
          'fill-color': P.parkFill,
          'fill-opacity': ['interpolate', ['linear'], ['zoom'], 6, 0.4, 12, 0.9],
        },
      },
      {
        id: 'park-outline',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'park',
        minzoom: 9,
        paint: {
          'line-color': P.parkOutline,
          'line-width': 1.1,
          'line-dasharray': [3, 2],
        },
      },
      // 5. 城市用地
      {
        id: 'landuse-residential',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landuse',
        minzoom: 8,
        filter: [
          'in',
          ['get', 'class'],
          ['literal', ['residential', 'suburb', 'neighbourhood']],
        ],
        paint: {
          'fill-color': P.residential,
          'fill-opacity': ['interpolate', ['linear'], ['zoom'], 8, 0.42, 13, 0.72],
        },
      },
      {
        id: 'landuse-commercial',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landuse',
        minzoom: 9,
        filter: ['in', ['get', 'class'], ['literal', ['commercial', 'retail']]],
        paint: { 'fill-color': P.commercial, 'fill-opacity': 0.72 },
      },
      {
        id: 'landuse-industrial',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landuse',
        minzoom: 9,
        filter: ['==', ['get', 'class'], 'industrial'],
        paint: { 'fill-color': P.industrial, 'fill-opacity': 0.62 },
      },
      {
        id: 'landuse-recreation',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landuse',
        minzoom: 9,
        filter: [
          'in',
          ['get', 'class'],
          ['literal', ['park', 'cemetery', 'recreation_ground', 'stadium', 'pitch']],
        ],
        paint: { 'fill-color': P.recreation, 'fill-opacity': 0.52 },
      },
      // 6. 机场
      {
        id: 'aeroway-area',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'aeroway',
        minzoom: 11,
        filter: ['==', ['geometry-type'], 'Polygon'],
        paint: { 'fill-color': P.aerowayFill, 'fill-opacity': 0.85 },
      },
      {
        id: 'aeroway-runway',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'aeroway',
        minzoom: 10,
        filter: ['in', ['get', 'class'], ['literal', ['runway', 'taxiway']]],
        paint: {
          'line-color': P.aerowayLine,
          'line-width': [
            'interpolate',
            ['linear'],
            ['zoom'],
            10, 1.5,
            14, ['match', ['get', 'class'], 'runway', 9, 4],
          ],
        },
      },
      // 7. 河流
      {
        id: 'waterway-line',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'waterway',
        layout: roundCap,
        paint: {
          'line-color': P.riverBlue,
          'line-width': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6, ['match', ['get', 'class'], 'river', 0.9, 0.4],
            11, ['match', ['get', 'class'], 'river', 2.4, 'canal', 1.6, 0.9],
            15, ['match', ['get', 'class'], 'river', 5.5, 'canal', 3.4, 1.8],
          ],
        },
      },
      // 8. 海面与海岸晕（与 3D 球体海色一致）
      {
        id: 'water-coastal-halo',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'water',
        layout: roundCap,
        paint: {
          'line-color': P.coastalHaloNe2,
          'line-opacity': 0.88,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 4.5, 11, 7.5, 15, 9],
        },
      },
      {
        id: 'water-fill',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'water',
        paint: {
          'fill-color': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6, P.oceanNe2,
            13, '#60badb',
          ],
        },
      },
      // 9. 建筑
      {
        id: 'building-footprint',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'building',
        minzoom: 12.5,
        paint: {
          'fill-color': P.buildingFillNe2,
          'fill-outline-color': P.buildingOutlineNe2,
          'fill-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            12.5, 0.0,
            13.5, 0.78,
            15.5, 0.9,
          ],
        },
      },
      // 10. 路网（12 层，暖色层级）
      roadLayer('road-path', {
        minzoom: 11,
        filter: roadFilter(['path', 'track', 'pedestrian']),
        paint: {
          'line-color': P.trailPath,
          'line-opacity': 0.56,
          'line-dasharray': [2.2, 2],
          'line-width': ['interpolate', ['linear'], ['zoom'], 11, 0.7, 15, 1.8],
        },
      }),
      roadLayer('road-minor-casing', {
        minzoom: 12,
        filter: roadFilter(['minor', 'service', 'street']),
        paint: {
          'line-color': P.minorCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 12, 1.1, 15, 5.2],
        },
      }),
      roadLayer('road-minor', {
        minzoom: 12,
        filter: roadFilter(['minor', 'service', 'street']),
        paint: {
          'line-color': P.minorLine,
          'line-width': ['interpolate', ['linear'], ['zoom'], 12, 0.6, 15, 3.6],
        },
      }),
      roadLayer('road-secondary-casing', {
        minzoom: 9,
        filter: roadFilter(['secondary', 'tertiary']),
        paint: {
          'line-color': P.secondaryCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 9, 1.2, 13, 3.8, 16, 8.2],
        },
      }),
      roadLayer('road-secondary', {
        minzoom: 9,
        filter: roadFilter(['secondary', 'tertiary']),
        paint: {
          'line-color': P.secondaryFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 9, 0.7, 13, 2.5, 16, 6.2],
        },
      }),
      roadLayer('road-primary-casing', {
        minzoom: 7.5,
        filter: ['==', ['get', 'class'], 'primary'],
        paint: {
          'line-color': P.primaryCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 7.5, 1.2, 12, 3.8, 16, 9.6],
        },
      }),
      roadLayer('road-primary', {
        minzoom: 7.5,
        filter: ['==', ['get', 'class'], 'primary'],
        paint: {
          'line-color': P.primaryFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 7.5, 0.7, 12, 2.6, 16, 7.6],
        },
      }),
      roadLayer('road-trunk-casing', {
        minzoom: 6.5,
        filter: ['==', ['get', 'class'], 'trunk'],
        paint: {
          'line-color': P.trunkCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6.5, 1.3, 12, 4.4, 16, 10.6],
        },
      }),
      roadLayer('road-trunk', {
        minzoom: 6.5,
        filter: ['==', ['get', 'class'], 'trunk'],
        paint: {
          'line-color': P.trunkFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6.5, 0.8, 12, 3.0, 16, 8.4],
        },
      }),
      roadLayer('road-motorway-casing', {
        minzoom: 6,
        filter: ['==', ['get', 'class'], 'motorway'],
        paint: {
          'line-color': P.motorwayCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 1.5, 12, 5.2, 16, 12.0],
        },
      }),
      roadLayer('road-motorway', {
        minzoom: 6,
        filter: ['==', ['get', 'class'], 'motorway'],
        paint: {
          'line-color': P.motorwayFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 0.9, 12, 3.6, 16, 9.5],
        },
      }),
      roadLayer('road-rail', {
        minzoom: 10,
        filter: roadFilter(['rail', 'transit']),
        paint: {
          'line-color': P.railLine,
          'line-opacity': 0.58,
          'line-dasharray': [3, 3],
          'line-width': ['interpolate', ['linear'], ['zoom'], 10, 0.8, 15, 1.8],
        },
      }),
      // 11. 边界（白国界 + 墨色晕）
      {
        id: 'boundary-region',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'boundary',
        minzoom: 6,
        filter: ['all', ['==', ['get', 'admin_level'], 4], ['!=', ['get', 'maritime'], 1]],
        paint: {
          'line-color': P.borderRegion,
          'line-width': 0.9,
          'line-dasharray': [3, 2],
        },
      },
      {
        id: 'boundary-country-halo',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'boundary',
        filter: ['all', ['==', ['get', 'admin_level'], 2], ['!=', ['get', 'maritime'], 1]],
        paint: {
          'line-color': P.borderCountryHalo,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 2.2, 11, 3.4],
        },
      },
      {
        id: 'boundary-country',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'boundary',
        filter: ['all', ['==', ['get', 'admin_level'], 2], ['!=', ['get', 'maritime'], 1]],
        paint: {
          'line-color': P.borderCountry,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 1.0, 11, 1.6],
          'line-opacity': 0.9,
        },
      },
      // 12. 标注（7 层；zh → zh-Hans → name → en）
      {
        id: 'label-water',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'water_name',
        minzoom: 6.5,
        layout: {
          'text-field': preferredName,
          'text-font': ['Noto Sans Italic'],
          'text-size': ['interpolate', ['linear'], ['zoom'], 6.5, 11, 12, 13.5],
          'text-letter-spacing': 0.14,
          'text-max-width': 7,
        },
        paint: {
          'text-color': P.labelWater,
          'text-halo-color': P.labelWaterHalo,
          'text-halo-width': 1.4,
        },
      },
      {
        id: 'label-mountain-peak',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'mountain_peak',
        minzoom: 9.5,
        layout: {
          'text-field': [
            'case',
            ['has', 'ele'],
            ['concat', '▲ ', preferredName, '\n', ['to-string', ['get', 'ele']], 'm'],
            ['concat', '▲ ', preferredName],
          ],
          'text-font': ['Noto Sans Regular'],
          'text-size': ['interpolate', ['linear'], ['zoom'], 9.5, 10, 14, 12],
          'text-max-width': 8,
        },
        paint: {
          'text-color': P.labelPeak,
          'text-halo-color': P.labelHalo,
          'text-halo-width': 1.5,
        },
      },
      {
        id: 'label-road',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'transportation_name',
        minzoom: 12.5,
        layout: {
          'symbol-placement': 'line',
          'text-field': preferredName,
          'text-font': ['Noto Sans Regular'],
          'text-size': 10.5,
          'text-max-angle': 30,
        },
        paint: {
          'text-color': P.labelMuted,
          'text-halo-color': P.labelHalo,
          'text-halo-width': 1.4,
        },
      },
      {
        id: 'label-place-minor',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'place',
        minzoom: 9.5,
        filter: [
          'in',
          ['get', 'class'],
          ['literal', ['village', 'suburb', 'neighbourhood', 'hamlet']],
        ],
        layout: {
          'text-field': preferredName,
          'text-font': ['Noto Sans Regular'],
          'text-size': ['interpolate', ['linear'], ['zoom'], 9.5, 10, 14, 12],
          'text-max-width': 8,
        },
        paint: {
          'text-color': P.labelMuted,
          'text-halo-color': P.labelHalo,
          'text-halo-width': 1.5,
        },
      },
      {
        id: 'label-place-town',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'place',
        minzoom: 7.5,
        filter: ['==', ['get', 'class'], 'town'],
        layout: {
          'text-field': preferredName,
          'text-font': ['Noto Sans Regular'],
          'text-size': ['interpolate', ['linear'], ['zoom'], 7.5, 10.5, 13, 13],
          'text-max-width': 8,
        },
        paint: {
          'text-color': P.labelInk,
          'text-halo-color': P.labelHalo,
          'text-halo-width': 1.6,
        },
      },
      {
        id: 'label-place-city',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'place',
        filter: ['in', ['get', 'class'], ['literal', ['city', 'state']]],
        layout: {
          'text-field': preferredName,
          'text-font': ['Noto Sans Bold'],
          'text-size': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6, ['match', ['get', 'class'], 'state', 11, 12],
            10, ['match', ['get', 'class'], 'state', 13, 14.5],
            12, ['match', ['get', 'class'], 'state', 13.5, 16],
          ],
          'text-letter-spacing': ['match', ['get', 'class'], 'state', 0.12, 0.02],
          'text-max-width': 8,
        },
        paint: {
          'text-color': P.labelInk,
          'text-halo-color': P.labelHalo,
          'text-halo-width': 1.8,
        },
      },
      {
        id: 'label-place-country',
        type: 'symbol',
        source: 'openmaptiles',
        'source-layer': 'place',
        maxzoom: 8.8,
        filter: ['==', ['get', 'class'], 'country'],
        layout: {
          'text-field': preferredName,
          'text-font': ['Noto Sans Bold'],
          'text-size': ['interpolate', ['linear'], ['zoom'], 5, 12, 8.5, 15.5],
          'text-letter-spacing': 0.2,
        },
        paint: {
          'text-color': P.labelCountryInk,
          'text-halo-color': P.labelHalo,
          'text-halo-width': 2.0,
        },
      },
    ],
  };
}
