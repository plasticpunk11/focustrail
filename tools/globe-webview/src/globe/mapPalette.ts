import type { StyleSpecification } from 'maplibre-gl';
import type { HikingDestination, GlobeStyleId } from './styles';

/**
 * Shared storybook cartographic color tokens used by BOTH the 3D globe's
 * client-side PBF canvas renderer and the 2D MapLibre GL vector map engine.
 * Single source of truth ensures zero visual seam during the 3D <-> 2D handoff.
 */
export const MAP_PALETTE = {
  // Oceans & coastal halos
  oceanVector: '#62c0e0',
  oceanVectorDeep: '#3ea9d4',
  oceanNe2: '#69c2e0',
  oceanNe2Deep: '#4aa8d1',
  coastalHaloVector: '#e8f7f9',
  coastalHaloNe2: '#e3f5f7',
  riverBlue: '#5ab5d6',
  riverBlueDeep: '#4da9cc',

  // Warm parchment land base (eliminates cold grey GIS look)
  landBaseVector: '#f2ede1',
  landBaseNe2: '#eee4cd',

  // Biomes & landcover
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

  // Urban fabric & buildings
  residential: '#e3d3ae',
  commercial: '#dac8a2',
  industrial: '#d4c3a3',
  recreation: '#96cf78',
  buildingFillVector: '#dfd1b6',
  buildingOutlineVector: '#c7b596',
  buildingFillNe2: '#dfd2b8',
  buildingOutlineNe2: '#c9b799',

  // Road hierarchy (warm editorial tones)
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

  // Boundaries & typography
  borderCountry: '#ffffff',
  borderCountryHalo: 'rgba(62, 78, 92, 0.28)',
  borderRegion: 'rgba(110, 98, 82, 0.34)',
  labelInk: '#2f3d48',
  labelMuted: '#586975',
  labelWater: '#216583',
  labelPeak: '#5b4c3b',
  labelHalo: 'rgba(255, 253, 246, 0.92)',
  labelWaterHalo: 'rgba(232, 247, 249, 0.88)',

  // Hiking route accents
  routePrimary: '#f28b30',
  routeGlow: '#ffcf73',
  routeInactive: '#d99b66',
} as const;

export const NE2_RASTER_URL =
  'https://klokantech.github.io/naturalearthtiles/tiles/natural_earth_2_shaded_relief.raster/{z}/{x}/{y}.png';

export const OPENFREEMAP_GLYPHS_URL =
  'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf';

/**
 * Shared zoom handoff thresholds expressed in both MapLibre 512px zoom (zMl)
 * and equivalent 256px slippy tile zoom (z256 = zMl + 1).
 *
 * Hysteresis gap (enter 7.50 -> exit 6.70 in zMl, i.e. z8.50 <-> z7.70 in 256px terms)
 * prevents flickering when scrolling right near the boundary.
 */
export const ZOOM_HANDOFF = {
  /** Start silently mounting/pre-warming MapLibre container */
  preloadZoomPct: 74,
  /** Start fading space/stars/rings/clouds/terminator and nudging toward flat look */
  fadeStartZoomPct: 78,
  /** Enter 2D MapLibre map seamlessly at 85% zoom */
  enter2DZoomPct: 85,
  /** Exit 2D MapLibre map back to 3D globe below 80% zoom (5% hysteresis gap) */
  exit2DZoomPct: 80,
  /** Minimum zoom allowed on the 2D MapLibre instance (supports scale-matched 85% at all latitudes) */
  map2DMinZoom: 2.0,
  /** Street-level maximum zoom (OpenFreeMap z14 overzooms cleanly to z16+) */
  map2DMaxZoom: 16.0,
  /** Default zoom when focusing a hiking destination while in 2D mode */
  destinationFocusMlZoom: 9.8,
  /** Default zoom when manually clicking '平面' from a far global view */
  manualEnterFallbackMlZoom: 4.5,
  /** Shared 3D sphere camera distance bounds for exact zoom% <-> distance conversion */
  minCamDist: 1.055,
  maxCamDist: 6.2,
} as const;

export function zoomPctToCamDistance(pct: number): number {
  const clamped = Math.max(0, Math.min(100, pct));
  return (
    ZOOM_HANDOFF.maxCamDist -
    (clamped / 100) * (ZOOM_HANDOFF.maxCamDist - ZOOM_HANDOFF.minCamDist)
  );
}

export function camDistanceToZoomPct(camDist: number): number {
  const raw =
    ((ZOOM_HANDOFF.maxCamDist - camDist) /
      (ZOOM_HANDOFF.maxCamDist - ZOOM_HANDOFF.minCamDist)) *
    100;
  return Math.max(0, Math.min(100, raw));
}

const MAX_MERC_LAT = 82.0;

export function clampMercatorLat(lat: number): number {
  return Math.max(-MAX_MERC_LAT, Math.min(MAX_MERC_LAT, lat));
}

export function normalizeLon(lon: number): number {
  let out = lon;
  while (out < -180) out += 360;
  while (out > 180) out -= 360;
  return out;
}

/**
 * Exact ground-resolution match: converts a 3D unit-sphere camera distance
 * to a continuous MapLibre GL (512px world) zoom level at latitude `lat`.
 */
export function globeDistanceToMapLibreZoom(
  camDist: number,
  lat: number,
  viewportHeight: number,
  fovDeg = 40,
  earthRadius = 1.0
): number {
  const safeSurfDist = Math.max(0.015, camDist - earthRadius);
  const cosLat = Math.max(0.12, Math.cos((clampMercatorLat(lat) * Math.PI) / 180));
  const halfFovTan = Math.tan(((fovDeg * 0.5) * Math.PI) / 180);
  const ratio =
    (2 * Math.PI * cosLat * Math.max(240, viewportHeight)) /
    (1024 * safeSurfDist * halfFovTan);
  return Math.max(0, Math.min(ZOOM_HANDOFF.map2DMaxZoom, Math.log2(ratio)));
}

/**
 * Exact inverse: converts a MapLibre GL continuous zoom level at latitude `lat`
 * back to the matching 3D unit-sphere camera distance.
 */
export function mapLibreZoomToGlobeDistance(
  zMl: number,
  lat: number,
  viewportHeight: number,
  fovDeg = 40,
  earthRadius = 1.0
): number {
  const cosLat = Math.max(0.12, Math.cos((clampMercatorLat(lat) * Math.PI) / 180));
  const halfFovTan = Math.tan(((fovDeg * 0.5) * Math.PI) / 180);
  const surfDist =
    (2 * Math.PI * cosLat * Math.max(240, viewportHeight)) /
    (1024 * Math.pow(2, zMl) * halfFovTan);
  return earthRadius + surfDist;
}

/**
 * Builds a complete custom MapLibre GL StyleSpecification styled identically to
 * the 3D globe's storybook watercolor ('ne2') or modern vector ('openfreemap') theme.
 */
export function buildStorybookMapStyle(
  styleId: GlobeStyleId,
  openFreeMapTileTemplate: string
): StyleSpecification {
  const isNe2 = styleId === 'ne2';
  const P = MAP_PALETTE;
  const preferredName = [
    'coalesce',
    ['get', 'name:zh'],
    ['get', 'name:zh-Hans'],
    ['get', 'name'],
    ['get', 'name:en'],
  ] as unknown as string;

  return {
    version: 8,
    name: isNe2 ? '山海绘卷 · 自然彩绘 2D' : '山海绘卷 · 矢量彩绘 2D',
    glyphs: OPENFREEMAP_GLYPHS_URL,
    sources: {
      openmaptiles: {
        type: 'vector',
        tiles: [openFreeMapTileTemplate],
        minzoom: 0,
        maxzoom: 14,
        attribution: 'OpenFreeMap · OpenStreetMap',
      },
      ne2relief: {
        type: 'raster',
        tiles: [NE2_RASTER_URL],
        tileSize: 256,
        minzoom: 0,
        maxzoom: 6,
        attribution: 'Natural Earth II (CC0)',
      },
    },
    layers: [
      // 1. Warm parchment land background
      {
        id: 'background',
        type: 'background',
        paint: {
          'background-color': isNe2 ? P.landBaseNe2 : P.landBaseVector,
        },
      },

      // 2. NE2 hand-tinted watercolor terrain underlay (dominant in 'ne2', gentle macro texture in 'openfreemap')
      {
        id: 'ne2-terrain-underlay',
        type: 'raster',
        source: 'ne2relief',
        paint: {
          'raster-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            5,
            isNe2 ? 0.92 : 0.25,
            8.5,
            isNe2 ? 0.68 : 0.08,
            11.5,
            isNe2 ? 0.36 : 0.0,
            14,
            isNe2 ? 0.14 : 0.0,
          ],
          'raster-saturation': isNe2 ? 0.36 : 0.2,
          'raster-contrast': isNe2 ? 0.12 : 0.06,
          'raster-brightness-min': 0.08,
          'raster-brightness-max': 0.96,
        },
      },

      // 3. Vector landcover biomes matching vectorTileCanvas.ts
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
            6,
            isNe2 ? P.forestSoft : P.wood,
            12,
            P.wood,
          ],
          'fill-opacity': isNe2
            ? ['interpolate', ['linear'], ['zoom'], 6, 0.34, 10, 0.56, 13, 0.72]
            : ['interpolate', ['linear'], ['zoom'], 6, 0.78, 12, 0.84],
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
          'fill-opacity': isNe2
            ? ['interpolate', ['linear'], ['zoom'], 6, 0.28, 10, 0.5, 13, 0.66]
            : ['interpolate', ['linear'], ['zoom'], 6, 0.74, 12, 0.8],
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
          'fill-opacity': isNe2
            ? ['interpolate', ['linear'], ['zoom'], 7, 0.25, 11, 0.48, 13, 0.62]
            : 0.68,
        },
      },
      {
        id: 'landcover-sand',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['sand', 'desert', 'bare']]],
        paint: {
          'fill-color': P.sand,
          'fill-opacity': isNe2 ? 0.52 : 0.82,
        },
      },
      {
        id: 'landcover-wetland',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['==', ['get', 'class'], 'wetland'],
        paint: {
          'fill-color': P.wetland,
          'fill-opacity': isNe2 ? 0.46 : 0.68,
        },
      },
      {
        id: 'landcover-rock',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['rock', 'scree']]],
        paint: {
          'fill-color': P.rock,
          'fill-opacity': isNe2 ? 0.48 : 0.68,
        },
      },
      {
        id: 'landcover-ice',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landcover',
        filter: ['in', ['get', 'class'], ['literal', ['ice', 'glacier']]],
        paint: {
          'fill-color': P.ice,
          'fill-opacity': 0.9,
        },
      },

      // 4. National parks & protected nature areas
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

      // 5. Landuse parchment urban blocks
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
        paint: {
          'fill-color': P.commercial,
          'fill-opacity': 0.72,
        },
      },
      {
        id: 'landuse-industrial',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'landuse',
        minzoom: 9,
        filter: ['==', ['get', 'class'], 'industrial'],
        paint: {
          'fill-color': P.industrial,
          'fill-opacity': 0.62,
        },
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
        paint: {
          'fill-color': P.recreation,
          'fill-opacity': 0.52,
        },
      },

      // 6. Aeroways (runways / aprons)
      {
        id: 'aeroway-area',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'aeroway',
        minzoom: 11,
        filter: ['==', ['geometry-type'], 'Polygon'],
        paint: {
          'fill-color': P.aerowayFill,
          'fill-opacity': 0.85,
        },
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
            10,
            1.5,
            14,
            ['match', ['get', 'class'], 'runway', 9, 4],
          ],
        },
      },

      // 7. Waterways (rivers, canals, streams)
      {
        id: 'waterway-line',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'waterway',
        layout: {
          'line-cap': 'round',
          'line-join': 'round',
        },
        paint: {
          'line-color': P.riverBlue,
          'line-width': [
            'interpolate',
            ['linear'],
            ['zoom'],
            6,
            ['match', ['get', 'class'], 'river', 0.9, 0.4],
            11,
            ['match', ['get', 'class'], 'river', 2.4, 'canal', 1.6, 0.9],
            15,
            ['match', ['get', 'class'], 'river', 5.5, 'canal', 3.4, 1.8],
          ],
        },
      },

      // 8. Oceans & lakes with creamy coastal shelf halo matching the 3D globe!
      {
        id: 'water-coastal-halo',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'water',
        layout: {
          'line-join': 'round',
          'line-cap': 'round',
        },
        paint: {
          'line-color': isNe2 ? P.coastalHaloNe2 : P.coastalHaloVector,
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
            6,
            isNe2 ? P.oceanNe2 : P.oceanVector,
            13,
            isNe2 ? '#60badb' : '#58b8da',
          ],
        },
      },

      // 9. Street-level building footprints (gentle warm editorial elevation feel)
      {
        id: 'building-footprint',
        type: 'fill',
        source: 'openmaptiles',
        'source-layer': 'building',
        minzoom: 12.5,
        paint: {
          'fill-color': isNe2 ? P.buildingFillNe2 : P.buildingFillVector,
          'fill-outline-color': isNe2
            ? P.buildingOutlineNe2
            : P.buildingOutlineVector,
          'fill-opacity': [
            'interpolate',
            ['linear'],
            ['zoom'],
            12.5,
            0.0,
            13.5,
            0.78,
            15.5,
            0.9,
          ],
        },
      },

      // 10. Transportation network (toggled cleanly by the '路网' layer switch)
      {
        id: 'road-path',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 11,
        filter: ['in', ['get', 'class'], ['literal', ['path', 'track', 'pedestrian']]],
        layout: {
          'line-cap': 'round',
          'line-join': 'round',
        },
        paint: {
          'line-color': P.trailPath,
          'line-opacity': 0.56,
          'line-dasharray': [2.2, 2],
          'line-width': ['interpolate', ['linear'], ['zoom'], 11, 0.7, 15, 1.8],
        },
      },
      {
        id: 'road-minor-casing',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 12,
        filter: ['in', ['get', 'class'], ['literal', ['minor', 'service', 'street']]],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.minorCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 12, 1.1, 15, 5.2],
        },
      },
      {
        id: 'road-minor',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 12,
        filter: ['in', ['get', 'class'], ['literal', ['minor', 'service', 'street']]],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.minorLine,
          'line-width': ['interpolate', ['linear'], ['zoom'], 12, 0.6, 15, 3.6],
        },
      },
      {
        id: 'road-secondary-casing',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 9,
        filter: ['in', ['get', 'class'], ['literal', ['secondary', 'tertiary']]],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.secondaryCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 9, 1.2, 13, 3.8, 16, 8.2],
        },
      },
      {
        id: 'road-secondary',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 9,
        filter: ['in', ['get', 'class'], ['literal', ['secondary', 'tertiary']]],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.secondaryFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 9, 0.7, 13, 2.5, 16, 6.2],
        },
      },
      {
        id: 'road-primary-casing',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 7.5,
        filter: ['==', ['get', 'class'], 'primary'],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.primaryCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 7.5, 1.2, 12, 3.8, 16, 9.6],
        },
      },
      {
        id: 'road-primary',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 7.5,
        filter: ['==', ['get', 'class'], 'primary'],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.primaryFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 7.5, 0.7, 12, 2.6, 16, 7.6],
        },
      },
      {
        id: 'road-trunk-casing',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 6.5,
        filter: ['==', ['get', 'class'], 'trunk'],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.trunkCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6.5, 1.3, 12, 4.4, 16, 10.6],
        },
      },
      {
        id: 'road-trunk',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 6.5,
        filter: ['==', ['get', 'class'], 'trunk'],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.trunkFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6.5, 0.8, 12, 3.0, 16, 8.4],
        },
      },
      {
        id: 'road-motorway-casing',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 6,
        filter: ['==', ['get', 'class'], 'motorway'],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.motorwayCasing,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 1.5, 12, 5.2, 16, 12.0],
        },
      },
      {
        id: 'road-motorway',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 6,
        filter: ['==', ['get', 'class'], 'motorway'],
        layout: { 'line-cap': 'round', 'line-join': 'round' },
        paint: {
          'line-color': P.motorwayFill,
          'line-width': ['interpolate', ['linear'], ['zoom'], 6, 0.9, 12, 3.6, 16, 9.5],
        },
      },
      {
        id: 'road-rail',
        type: 'line',
        source: 'openmaptiles',
        'source-layer': 'transportation',
        minzoom: 10,
        filter: ['in', ['get', 'class'], ['literal', ['rail', 'transit']]],
        paint: {
          'line-color': P.railLine,
          'line-opacity': 0.58,
          'line-dasharray': [3, 3],
          'line-width': ['interpolate', ['linear'], ['zoom'], 10, 0.8, 15, 1.8],
        },
      },

      // 11. Subtle national & regional borders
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

      // 12. Collision-free cartographic typography (localIdeographFontFamily renders crisp CJK!)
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
          ] as unknown as string,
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
            6,
            ['match', ['get', 'class'], 'state', 11, 12],
            10,
            ['match', ['get', 'class'], 'state', 13, 14.5],
            12,
            ['match', ['get', 'class'], 'state', 13.5, 16],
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
          'text-color': '#3a4954',
          'text-halo-color': P.labelHalo,
          'text-halo-width': 2.0,
        },
      },
    ],
  };
}

/** Smooth Catmull-Rom 2D interpolation in [lon, lat] matching the 3D globe trail ribbons */
function smoothRouteCoords(waypoints: Array<[number, number, number]>, steps = 64): Array<[number, number]> {
  if (waypoints.length < 2) {
    return waypoints.map(([lat, lon]) => [lon, lat]);
  }
  const pts = waypoints.map(([lat, lon]) => [lon, lat] as [number, number]);
  const out: Array<[number, number]> = [];

  for (let i = 0; i < pts.length - 1; i++) {
    const p0 = pts[Math.max(0, i - 1)];
    const p1 = pts[i];
    const p2 = pts[i + 1];
    const p3 = pts[Math.min(pts.length - 1, i + 2)];
    const segSteps = Math.max(8, Math.round(steps / (pts.length - 1)));
    for (let s = 0; s < segSteps; s++) {
      const t = s / segSteps;
      const t2 = t * t;
      const t3 = t2 * t;
      const lon =
        0.5 *
        (2 * p1[0] +
          (-p0[0] + p2[0]) * t +
          (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 +
          (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3);
      const lat =
        0.5 *
        (2 * p1[1] +
          (-p0[1] + p2[1]) * t +
          (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 +
          (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3);
      out.push([lon, lat]);
    }
  }
  out.push(pts[pts.length - 1]);
  return out;
}

export function buildRoutesGeoJson(destinations: HikingDestination[]): GeoJSON.FeatureCollection {
  const features: GeoJSON.Feature[] = [];
  for (const dest of destinations) {
    for (const route of dest.routes) {
      const coords = smoothRouteCoords(route.waypoints, 60);
      features.push({
        type: 'Feature',
        properties: {
          destinationId: dest.id,
          routeId: route.id,
          name: route.name,
        },
        geometry: {
          type: 'LineString',
          coordinates: coords,
        },
      });
    }
  }
  return {
    type: 'FeatureCollection',
    features,
  };
}

export function buildRouteEndpointsGeoJson(
  destinations: HikingDestination[]
): GeoJSON.FeatureCollection {
  const features: GeoJSON.Feature[] = [];
  for (const dest of destinations) {
    for (const route of dest.routes) {
      if (route.waypoints.length === 0) continue;
      const start = route.waypoints[0];
      const end = route.waypoints[route.waypoints.length - 1];
      features.push({
        type: 'Feature',
        properties: {
          destinationId: dest.id,
          routeId: route.id,
          kind: 'start',
        },
        geometry: {
          type: 'Point',
          coordinates: [start[1], start[0]],
        },
      });
      features.push({
        type: 'Feature',
        properties: {
          destinationId: dest.id,
          routeId: route.id,
          kind: 'end',
        },
        geometry: {
          type: 'Point',
          coordinates: [end[1], end[0]],
        },
      });
    }
  }
  return {
    type: 'FeatureCollection',
    features,
  };
}

export function buildDestinationAnchorsGeoJson(
  destinations: HikingDestination[]
): GeoJSON.FeatureCollection {
  return {
    type: 'FeatureCollection',
    features: destinations.map((dest) => ({
      type: 'Feature',
      properties: {
        destinationId: dest.id,
        name: dest.name,
      },
      geometry: {
        type: 'Point',
        coordinates: [dest.lon, dest.lat],
      },
    })),
  };
}

export const ROAD_LAYER_IDS = [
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
] as const;

export const LABEL_LAYER_IDS = [
  'label-water',
  'label-mountain-peak',
  'label-road',
  'label-place-minor',
  'label-place-town',
  'label-place-city',
  'label-place-country',
] as const;

export const BORDER_LAYER_IDS = [
  'boundary-region',
  'boundary-country-halo',
  'boundary-country',
] as const;
