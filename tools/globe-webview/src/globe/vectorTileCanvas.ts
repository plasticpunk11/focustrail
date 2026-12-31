import { VectorTile, type VectorTileFeature } from '@mapbox/vector-tile';
import { PbfReader } from 'pbf';
import { MAP_PALETTE } from './mapPalette';

const OPENFREEMAP_TILEJSON_URL = 'https://tiles.openfreemap.org/planet';
const OPENFREEMAP_FALLBACK_TEMPLATE =
  'https://tiles.openfreemap.org/planet/20261220_080001_pt/{z}/{x}/{y}.pbf';

let cachedTileTemplate: string | null = null;
let templatePromise: Promise<string> | null = null;

/**
 * Fetches the active OpenFreeMap planet vector tile URL template so weekly
 * snapshot rotations never break tile streaming.
 */
export function getOpenFreeMapTileTemplate(): Promise<string> {
  if (cachedTileTemplate) return Promise.resolve(cachedTileTemplate);
  if (templatePromise) return templatePromise;

  templatePromise = fetch(OPENFREEMAP_TILEJSON_URL)
    .then((res) => {
      if (!res.ok) throw new Error(`TileJSON HTTP ${res.status}`);
      return res.json() as Promise<{ tiles?: string[] }>;
    })
    .then((json) => {
      const tpl = json?.tiles?.[0];
      cachedTileTemplate =
        typeof tpl === 'string' && tpl.includes('{z}')
          ? tpl
          : OPENFREEMAP_FALLBACK_TEMPLATE;
      return cachedTileTemplate;
    })
    .catch(() => {
      cachedTileTemplate = OPENFREEMAP_FALLBACK_TEMPLATE;
      return cachedTileTemplate;
    });

  return templatePromise;
}

function traceFeatureRings(
  ctx: CanvasRenderingContext2D,
  feature: VectorTileFeature,
  scale: number
): void {
  const geom = feature.loadGeometry();
  ctx.beginPath();
  for (let i = 0; i < geom.length; i++) {
    const ring = geom[i];
    if (ring.length === 0) continue;
    ctx.moveTo(ring[0].x * scale, ring[0].y * scale);
    for (let j = 1; j < ring.length; j++) {
      ctx.lineTo(ring[j].x * scale, ring[j].y * scale);
    }
    if (feature.type === 3) {
      ctx.closePath();
    }
  }
}

function pickLandcoverColor(cls: string): string | null {
  switch (cls) {
    case 'wood':
    case 'forest':
      return MAP_PALETTE.wood;
    case 'grass':
    case 'meadow':
      return MAP_PALETTE.grass;
    case 'farmland':
    case 'crop':
      return MAP_PALETTE.farmland;
    case 'sand':
    case 'desert':
    case 'bare':
      return MAP_PALETTE.sand;
    case 'wetland':
      return MAP_PALETTE.wetland;
    case 'rock':
    case 'scree':
      return MAP_PALETTE.rock;
    case 'ice':
    case 'glacier':
      return MAP_PALETTE.ice;
    default:
      return null;
  }
}

function pickLanduseColor(cls: string): string | null {
  switch (cls) {
    case 'residential':
    case 'suburb':
    case 'neighbourhood':
      return 'rgba(227, 211, 174, 0.72)';
    case 'commercial':
    case 'industrial':
    case 'retail':
      return 'rgba(218, 200, 162, 0.72)';
    case 'park':
    case 'grass':
    case 'cemetery':
    case 'recreation_ground':
      return 'rgba(122, 198, 92, 0.65)';
    default:
      return null;
  }
}

/**
 * Renders an OpenFreeMap PBF vector tile into a crisp, label-free storybook biome
 * canvas texture. Leaves unpainted land pixels transparent so the Natural Earth II
 * macro-biome base shows deserts/mountains naturally while crisp OSM vector forests,
 * parks, farmland, cities, rivers, lakes, and cerulean coastal shelves sit on top.
 */
export function renderOpenFreeMapTileToCanvas(
  buffer: ArrayBuffer,
  size = 512
): HTMLCanvasElement {
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d');
  if (!ctx) return canvas;

  const tile = new VectorTile(new PbfReader(new Uint8Array(buffer)));
  ctx.clearRect(0, 0, size, size);
  ctx.lineJoin = 'round';
  ctx.lineCap = 'round';

  // 1. Landcover biomes (woods, grass, farmland, sand/desert, wetland, rock, ice)
  const landcover = tile.layers.landcover;
  if (landcover) {
    const scale = size / landcover.extent;
    for (let i = 0; i < landcover.length; i++) {
      const f = landcover.feature(i);
      if (f.type !== 3) continue;
      const cls = String(f.properties.class ?? '');
      const col = pickLandcoverColor(cls);
      if (!col) continue;
      traceFeatureRings(ctx, f, scale);
      ctx.fillStyle = col;
      ctx.fill('evenodd');
    }
  }

  // 2. National parks & protected nature areas (gentle lush green wash)
  const park = tile.layers.park;
  if (park) {
    const scale = size / park.extent;
    ctx.fillStyle = 'rgba(92, 174, 78, 0.34)';
    for (let i = 0; i < park.length; i++) {
      const f = park.feature(i);
      if (f.type !== 3) continue;
      traceFeatureRings(ctx, f, scale);
      ctx.fill('evenodd');
    }
  }

  // 3. Soft parchment-sand urban areas
  const landuse = tile.layers.landuse;
  if (landuse) {
    const scale = size / landuse.extent;
    for (let i = 0; i < landuse.length; i++) {
      const f = landuse.feature(i);
      if (f.type !== 3) continue;
      const cls = String(f.properties.class ?? '');
      const col = pickLanduseColor(cls);
      if (!col) continue;
      traceFeatureRings(ctx, f, scale);
      ctx.fillStyle = col;
      ctx.fill('evenodd');
    }
  }

  // 4. Rivers & canals
  const waterway = tile.layers.waterway;
  if (waterway) {
    const scale = size / waterway.extent;
    ctx.strokeStyle = '#5ab5d6';
    for (let i = 0; i < waterway.length; i++) {
      const f = waterway.feature(i);
      if (f.type !== 2) continue;
      const cls = String(f.properties.class ?? '');
      ctx.lineWidth = cls === 'river' ? 2.4 : cls === 'canal' ? 1.5 : 0.9;
      traceFeatureRings(ctx, f, scale);
      ctx.stroke();
    }
  }

  // 5. Oceans & lakes with creamy-white coastal shelf glow (matching illustrated globe style)
  const water = tile.layers.water;
  if (water) {
    const scale = size / water.extent;
    // Pass A: Soft creamy coastal shelf halo behind shorelines
    ctx.strokeStyle = 'rgba(232, 247, 249, 0.85)';
    ctx.lineWidth = 5.5;
    for (let i = 0; i < water.length; i++) {
      const f = water.feature(i);
      if (f.type !== 3) continue;
      traceFeatureRings(ctx, f, scale);
      ctx.stroke();
    }
    // Pass B: Sunlit cerulean ocean fill
    ctx.fillStyle = '#62c0e0';
    for (let i = 0; i < water.length; i++) {
      const f = water.feature(i);
      if (f.type !== 3) continue;
      traceFeatureRings(ctx, f, scale);
      ctx.fill('evenodd');
    }
  }

  // All text/symbol layers (place, water_name, poi, transportation_name, etc.) intentionally omitted!
  return canvas;
}
