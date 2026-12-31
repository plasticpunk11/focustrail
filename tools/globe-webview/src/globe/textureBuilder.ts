import * as THREE from 'three';
import { feature, mesh as topoMesh } from 'topojson-client';
import type { Topology, GeometryCollection } from 'topojson-specification';
import type { FeatureCollection, Geometry, Position } from 'geojson';
import worldAtlas from 'world-atlas/countries-50m.json';
import {
  COUNTRY_NAME_ZH,
  DESERT_ENVELOPES,
  MOUNTAIN_ENVELOPES,
  NIGHT_CORRIDORS,
  RAINFOREST_ENVELOPES,
  formatOceanName,
} from './geoData';
import type { GlobeStyleId, StylePalette } from './styles';
import { GLOBE_STYLES } from './styles';

interface CountryProperties {
  name?: string;
}

export interface GlobeTextureBundle {
  dayMap: THREE.CanvasTexture;
  normalMap: THREE.DataTexture;
  dataMap: THREE.DataTexture; // R=roughness, G=landMask, B=elevation
  nightMap: THREE.CanvasTexture;
  dispose: () => void;
}

const TEX_W = 2048;
const TEX_H = 1024;
const FIELD_W = 1024; // High-efficiency elevation & distance field resolution (upsampled smoothly)
const FIELD_H = 512;
const PICK_W = 720;
const PICK_H = 360;

// Deterministic PRNG
function seededRandom(seed: number): () => number {
  let s = seed % 2147483647;
  if (s <= 0) s += 2147483646;
  return () => {
    s = (s * 16807) % 2147483647;
    return (s - 1) / 2147483646;
  };
}

// Fast 3D unit-sphere value noise (seamless across poles & antimeridian!)
function hash3(ix: number, iy: number, iz: number): number {
  let n = Math.imul(ix, 374761393) + Math.imul(iy, 668265263) + Math.imul(iz, 2147483647);
  n = (n ^ (n >>> 13)) | 0;
  n = Math.imul(n, 1274126177);
  return ((n ^ (n >>> 16)) >>> 0) / 4294967295;
}

function fade(t: number): number {
  return t * t * (3 - 2 * t);
}

function noise3(x: number, y: number, z: number): number {
  const ix = Math.floor(x);
  const iy = Math.floor(y);
  const iz = Math.floor(z);
  const fx = fade(x - ix);
  const fy = fade(y - iy);
  const fz = fade(z - iz);

  const n000 = hash3(ix, iy, iz);
  const n100 = hash3(ix + 1, iy, iz);
  const n010 = hash3(ix, iy + 1, iz);
  const n110 = hash3(ix + 1, iy + 1, iz);
  const n001 = hash3(ix, iy, iz + 1);
  const n101 = hash3(ix + 1, iy, iz + 1);
  const n011 = hash3(ix, iy + 1, iz + 1);
  const n111 = hash3(ix + 1, iy + 1, iz + 1);

  const nx00 = n000 + (n100 - n000) * fx;
  const nx10 = n010 + (n110 - n010) * fx;
  const nx01 = n001 + (n101 - n001) * fx;
  const nx11 = n011 + (n111 - n011) * fx;

  const nxy0 = nx00 + (nx10 - nx00) * fy;
  const nxy1 = nx01 + (nx11 - nx01) * fy;
  return nxy0 + (nxy1 - nxy0) * fz;
}

function fbm3(x: number, y: number, z: number, octaves = 4): number {
  let sum = 0;
  let amp = 0.5;
  let freq = 1.0;
  let norm = 0;
  for (let i = 0; i < octaves; i++) {
    sum += amp * noise3(x * freq, y * freq, z * freq);
    norm += amp;
    freq *= 2.07;
    amp *= 0.5;
  }
  return sum / norm;
}

function ridged3(x: number, y: number, z: number, octaves = 4): number {
  let sum = 0;
  let amp = 0.5;
  let freq = 1.0;
  let norm = 0;
  for (let i = 0; i < octaves; i++) {
    const v = 1.0 - Math.abs(noise3(x * freq, y * freq, z * freq) * 2.0 - 1.0);
    sum += amp * v * v;
    norm += amp;
    freq *= 2.13;
    amp *= 0.5;
  }
  return sum / norm;
}

// Color helper
interface RGB {
  r: number;
  g: number;
  b: number;
}

function hexToRgb(hex: string): RGB {
  const c = new THREE.Color(hex);
  return { r: c.r * 255, g: c.g * 255, b: c.b * 255 };
}

function mixRgb(a: RGB, b: RGB, t: number): RGB {
  const k = Math.max(0, Math.min(1, t));
  return {
    r: a.r + (b.r - a.r) * k,
    g: a.g + (b.g - a.g) * k,
    b: a.b + (b.b - a.b) * k,
  };
}

function smoothstep(e0: number, e1: number, x: number): number {
  const t = Math.max(0, Math.min(1, (x - e0) / (e1 - e0)));
  return t * t * (3 - 2 * t);
}

// Parse 50m topojson once
const topology = worldAtlas as unknown as Topology<{
  countries: GeometryCollection<CountryProperties>;
  land: GeometryCollection;
}>;

const countriesFC = feature(
  topology,
  topology.objects.countries
) as unknown as FeatureCollection<Geometry, CountryProperties>;

const countryBordersMesh = topoMesh(
  topology,
  topology.objects.countries,
  (a, b) => a !== b
);

const coastlinesMesh = topoMesh(
  topology,
  topology.objects.countries,
  (a, b) => a === b
);

function lonToX(lon: number, width: number): number {
  return ((lon + 180) / 360) * width;
}

function latToY(lat: number, height: number): number {
  return ((90 - lat) / 180) * height;
}

function traceRing(
  ctx: CanvasRenderingContext2D,
  ring: Position[],
  width: number,
  height: number
): void {
  if (ring.length < 2) return;
  let prevX = lonToX(ring[0][0], width);
  let prevY = latToY(ring[0][1], height);
  ctx.moveTo(prevX, prevY);
  for (let i = 1; i < ring.length; i++) {
    const x = lonToX(ring[i][0], width);
    const y = latToY(ring[i][1], height);
    if (Math.abs(x - prevX) > width * 0.5) {
      ctx.moveTo(x, y);
    } else {
      ctx.lineTo(x, y);
    }
    prevX = x;
    prevY = y;
  }
}

function traceGeometry(
  ctx: CanvasRenderingContext2D,
  geom: Geometry | null,
  width: number,
  height: number
): void {
  if (!geom) return;
  if (geom.type === 'Polygon') {
    for (const ring of geom.coordinates) traceRing(ctx, ring, width, height);
  } else if (geom.type === 'MultiPolygon') {
    for (const poly of geom.coordinates) {
      for (const ring of poly) traceRing(ctx, ring, width, height);
    }
  } else if (geom.type === 'MultiLineString') {
    for (const line of geom.coordinates) traceRing(ctx, line, width, height);
  } else if (geom.type === 'LineString') {
    traceRing(ctx, geom.coordinates, width, height);
  }
}

// Fast O(1) hover picking canvas
let pickBuffer: Uint8ClampedArray | null = null;
const pickCountryNames: string[] = [''];

function ensurePickBuffer(): Uint8ClampedArray {
  if (pickBuffer) return pickBuffer;
  const canvas = document.createElement('canvas');
  canvas.width = PICK_W;
  canvas.height = PICK_H;
  const ctx = canvas.getContext('2d', { willReadFrequently: true });
  if (!ctx) {
    pickBuffer = new Uint8ClampedArray(PICK_W * PICK_H * 4);
    return pickBuffer;
  }

  ctx.fillStyle = 'rgb(0,0,0)';
  ctx.fillRect(0, 0, PICK_W, PICK_H);
  countriesFC.features.forEach((feat, idx) => {
    const id = idx + 1;
    const r = id & 255;
    const g = (id >> 8) & 255;
    pickCountryNames[id] = feat.properties?.name ?? '';
    ctx.fillStyle = `rgb(${r},${g},0)`;
    ctx.beginPath();
    traceGeometry(ctx, feat.geometry, PICK_W, PICK_H);
    ctx.fill('evenodd');
  });

  pickBuffer = ctx.getImageData(0, 0, PICK_W, PICK_H).data;
  return pickBuffer;
}

export function pickRegionAtLatLon(
  lat: number,
  lon: number
): { name: string; category: 'country' | 'ocean' } {
  const buf = ensurePickBuffer();
  const px = Math.min(PICK_W - 1, Math.max(0, Math.floor(lonToX(lon, PICK_W))));
  const py = Math.min(PICK_H - 1, Math.max(0, Math.floor(latToY(lat, PICK_H))));
  const offset = (py * PICK_W + px) * 4;
  const id = buf[offset] + (buf[offset + 1] << 8);
  if (id > 0 && pickCountryNames[id]) {
    const eng = pickCountryNames[id];
    return { name: COUNTRY_NAME_ZH[eng] ?? eng, category: 'country' };
  }
  return { name: formatOceanName(lat, lon), category: 'ocean' };
}

// Coordinate conversions aligned precisely to Three.js SphereGeometry
export function latLonToVec3(
  lat: number,
  lon: number,
  radius: number,
  target = new THREE.Vector3()
): THREE.Vector3 {
  const phi = THREE.MathUtils.degToRad(90 - lat);
  const theta = THREE.MathUtils.degToRad(lon + 180);
  target.set(
    -radius * Math.sin(phi) * Math.cos(theta),
    radius * Math.cos(phi),
    radius * Math.sin(phi) * Math.sin(theta)
  );
  return target;
}

export function vec3ToLatLon(v: THREE.Vector3): { lat: number; lon: number } {
  const len = v.length() || 1;
  const ny = THREE.MathUtils.clamp(v.y / len, -1, 1);
  const lat = 90 - THREE.MathUtils.radToDeg(Math.acos(ny));
  const theta = Math.atan2(v.z / len, -v.x / len);
  let lon = THREE.MathUtils.radToDeg(theta) - 180;
  if (lon < -180) lon += 360;
  if (lon > 180) lon -= 360;
  return { lat, lon };
}

// Precomputed shared geographic fields (computed once across all styles!)
interface GeoFields {
  landMaskTexCanvas: HTMLCanvasElement;
  landBinary: Uint8Array;      // FIELD_W * FIELD_H (0 ocean, 1 land)
  oceanDist: Float32Array;     // distance to land in pixels (0 on land, 0..maxD in ocean)
  landDist: Float32Array;      // distance inland in pixels (0 in ocean)
  elevation: Float32Array;     // 0..1 normalized terrain elevation on land
  arid: Float32Array;          // 0..1 desert weight
  rainforest: Float32Array;    // 0..1 rainforest weight
  greenlandMask: Uint8Array;   // 1 on Greenland/Antarctica ice caps
  noiseDetail: Float32Array;   // soft gouache brush modulation
}

let cachedFields: GeoFields | null = null;
let cachedNormalMap: THREE.DataTexture | null = null;
let cachedDataMap: THREE.DataTexture | null = null;
let cachedNightMap: THREE.CanvasTexture | null = null;
const styleDayCache = new Map<GlobeStyleId, THREE.CanvasTexture>();

// Fast 2-pass chamfer distance transform wrapping horizontally around the globe
function computeDistanceField(source: Uint8Array, targetIsZero: number, w: number, h: number, maxDist: number): Float32Array {
  const dist = new Float32Array(w * h);
  for (let i = 0; i < w * h; i++) {
    dist[i] = source[i] === targetIsZero ? 0 : maxDist;
  }

  const d1 = 1.0;
  const d2 = 1.4142;

  // Forward pass
  for (let y = 0; y < h; y++) {
    const row = y * w;
    for (let x = 0; x < w; x++) {
      const idx = row + x;
      let v = dist[idx];
      if (v === 0) continue;
      const xl = x > 0 ? x - 1 : w - 1;
      const xr = x < w - 1 ? x + 1 : 0;
      if (dist[row + xl] + d1 < v) v = dist[row + xl] + d1;
      if (y > 0) {
        const up = row - w;
        if (dist[up + x] + d1 < v) v = dist[up + x] + d1;
        if (dist[up + xl] + d2 < v) v = dist[up + xl] + d2;
        if (dist[up + xr] + d2 < v) v = dist[up + xr] + d2;
      }
      dist[idx] = v;
    }
  }

  // Backward pass
  for (let y = h - 1; y >= 0; y--) {
    const row = y * w;
    for (let x = w - 1; x >= 0; x--) {
      const idx = row + x;
      let v = dist[idx];
      if (v === 0) continue;
      const xr = x < w - 1 ? x + 1 : 0;
      const xl = x > 0 ? x - 1 : w - 1;
      if (dist[row + xr] + d1 < v) v = dist[row + xr] + d1;
      if (y < h - 1) {
        const dn = row + w;
        if (dist[dn + x] + d1 < v) v = dist[dn + x] + d1;
        if (dist[dn + xr] + d2 < v) v = dist[dn + xr] + d2;
        if (dist[dn + xl] + d2 < v) v = dist[dn + xl] + d2;
      }
      dist[idx] = v;
    }
  }

  return dist;
}

function envelopeWeight(
  lat: number,
  lon: number,
  list: Array<[number, number, number, number, number]>
): number {
  let maxW = 0;
  for (let i = 0; i < list.length; i++) {
    const [clat, clon, rlat, rlon, w] = list[i];
    let dlon = Math.abs(lon - clon);
    if (dlon > 180) dlon = 360 - dlon;
    const dlat = lat - clat;
    const nx = dlon / rlon;
    const ny = dlat / rlat;
    const d2 = nx * nx + ny * ny;
    if (d2 < 1.35) {
      const falloff = Math.exp(-d2 * 2.15) * w;
      if (falloff > maxW) maxW = falloff;
    }
  }
  return Math.min(1, maxW);
}

function ensureGeoFields(): GeoFields {
  if (cachedFields) return cachedFields;

  // High-res land mask canvas for razor-sharp coastlines & night-light clipping
  const landMaskTexCanvas = document.createElement('canvas');
  landMaskTexCanvas.width = TEX_W;
  landMaskTexCanvas.height = TEX_H;
  const lmCtx = landMaskTexCanvas.getContext('2d')!;
  lmCtx.fillStyle = '#000000';
  lmCtx.fillRect(0, 0, TEX_W, TEX_H);
  lmCtx.fillStyle = '#ffffff';
  lmCtx.beginPath();
  for (const feat of countriesFC.features) {
    traceGeometry(lmCtx, feat.geometry, TEX_W, TEX_H);
  }
  lmCtx.fill('evenodd');

  // Downsample binary mask to FIELD_W x FIELD_H for super fast distance & relief synthesis
  const fCanvas = document.createElement('canvas');
  fCanvas.width = FIELD_W;
  fCanvas.height = FIELD_H;
  const fCtx = fCanvas.getContext('2d', { willReadFrequently: true })!;
  fCtx.drawImage(landMaskTexCanvas, 0, 0, FIELD_W, FIELD_H);
  const fImg = fCtx.getImageData(0, 0, FIELD_W, FIELD_H).data;

  const landBinary = new Uint8Array(FIELD_W * FIELD_H);
  for (let i = 0; i < FIELD_W * FIELD_H; i++) {
    landBinary[i] = fImg[i * 4] > 110 ? 1 : 0;
  }

  // Separate Greenland/Antarctica ice-sheet mask
  const iceCanvas = document.createElement('canvas');
  iceCanvas.width = FIELD_W;
  iceCanvas.height = FIELD_H;
  const iceCtx = iceCanvas.getContext('2d', { willReadFrequently: true })!;
  iceCtx.fillStyle = '#000000';
  iceCtx.fillRect(0, 0, FIELD_W, FIELD_H);
  iceCtx.fillStyle = '#ffffff';
  iceCtx.beginPath();
  for (const feat of countriesFC.features) {
    const nm = feat.properties?.name ?? '';
    if (nm === 'Greenland' || nm === 'Antarctica') {
      traceGeometry(iceCtx, feat.geometry, FIELD_W, FIELD_H);
    }
  }
  iceCtx.fill('evenodd');
  const iceImg = iceCtx.getImageData(0, 0, FIELD_W, FIELD_H).data;
  const greenlandMask = new Uint8Array(FIELD_W * FIELD_H);
  for (let i = 0; i < FIELD_W * FIELD_H; i++) {
    greenlandMask[i] = iceImg[i * 4] > 120 ? 1 : 0;
  }

  const oceanDist = computeDistanceField(landBinary, 1, FIELD_W, FIELD_H, 68);
  const landDist = computeDistanceField(landBinary, 0, FIELD_W, FIELD_H, 42);

  const elevation = new Float32Array(FIELD_W * FIELD_H);
  const arid = new Float32Array(FIELD_W * FIELD_H);
  const rainforest = new Float32Array(FIELD_W * FIELD_H);
  const noiseDetail = new Float32Array(FIELD_W * FIELD_H);

  for (let y = 0; y < FIELD_H; y++) {
    const lat = 90 - ((y + 0.5) / FIELD_H) * 180;
    const phi = THREE.MathUtils.degToRad(90 - lat);
    const sinPhi = Math.sin(phi);
    const cosPhi = Math.cos(phi);

    for (let x = 0; x < FIELD_W; x++) {
      const idx = y * FIELD_W + x;
      const lon = ((x + 0.5) / FIELD_W) * 360 - 180;
      const theta = THREE.MathUtils.degToRad(lon + 180);

      // 3D unit sphere position — completely seamless across poles and antimeridian!
      const sx = -sinPhi * Math.cos(theta);
      const sy = cosPhi;
      const sz = sinPhi * Math.sin(theta);

      const macro = fbm3(sx * 4.2, sy * 4.2, sz * 4.2, 4);
      const ridge = ridged3(sx * 12.5 + 3.1, sy * 12.5 - 1.7, sz * 12.5 + 2.4, 4);
      const fine = ridged3(sx * 28.0 - 4.2, sy * 28.0 + 5.1, sz * 28.0 - 0.8, 3);
      noiseDetail[idx] = macro;

      if (landBinary[idx] === 1) {
        const inlandT = smoothstep(0, 14, landDist[idx]);
        const mEnv = envelopeWeight(lat, lon, MOUNTAIN_ENVELOPES);
        const ice = greenlandMask[idx] === 1;

        // Combine coastal ramp + macro hills + sculpted real-world mountain chains
        let h = 0.08 + inlandT * 0.14 + macro * 0.18;
        h += mEnv * (0.34 + ridge * 0.52 + fine * 0.24);
        h += (1 - mEnv) * ridge * 0.12 * inlandT;
        if (ice) {
          h = 0.34 + inlandT * 0.22 + macro * 0.1 + ridge * 0.12;
        }
        elevation[idx] = Math.min(1, h);

        const dEnv = envelopeWeight(lat, lon, DESERT_ENVELOPES);
        const rEnv = envelopeWeight(lat, lon, RAINFOREST_ENVELOPES);
        arid[idx] = Math.min(1, Math.max(0, dEnv * (0.78 + macro * 0.35)));
        rainforest[idx] = Math.min(1, Math.max(0, rEnv * (0.75 + macro * 0.35)));
      } else {
        // Store gentle continental shelf depth modulation for subtle ocean normal detail
        elevation[idx] = 0;
        arid[idx] = 0;
        rainforest[idx] = 0;
      }
    }
  }

  cachedFields = {
    landMaskTexCanvas,
    landBinary,
    oceanDist,
    landDist,
    elevation,
    arid,
    rainforest,
    greenlandMask,
    noiseDetail,
  };
  return cachedFields;
}

// Bilinear sampler for float fields
function sampleField(buf: Float32Array, u: number, v: number, w: number, h: number): number {
  const fx = u * w - 0.5;
  const fy = Math.max(0, Math.min(h - 1.001, v * h - 0.5));
  const x0 = ((Math.floor(fx) % w) + w) % w;
  const x1 = (x0 + 1) % w;
  const y0 = Math.floor(fy);
  const y1 = Math.min(h - 1, y0 + 1);
  const tx = fx - Math.floor(fx);
  const ty = fy - y0;

  const v00 = buf[y0 * w + x0];
  const v10 = buf[y0 * w + x1];
  const v01 = buf[y1 * w + x0];
  const v11 = buf[y1 * w + x1];

  const top = v00 + (v10 - v00) * tx;
  const bot = v01 + (v11 - v01) * tx;
  return top + (bot - top) * ty;
}

// Build Tangent-Space Normal Map & Packed Data Map (R=roughness, G=landMask, B=elevation)
function ensureSurfaceMaps(fields: GeoFields, maxAnisotropy: number): {
  normalMap: THREE.DataTexture;
  dataMap: THREE.DataTexture;
} {
  if (cachedNormalMap && cachedDataMap) {
    return { normalMap: cachedNormalMap, dataMap: cachedDataMap };
  }

  const w = FIELD_W;
  const h = FIELD_H;
  const normBytes = new Uint8Array(w * h * 4);
  const dataBytes = new Uint8Array(w * h * 4);

  // Unified height surface (negative shelf dip in ocean, sculpted mountain ridges on land)
  const heightMap = new Float32Array(w * h);
  for (let i = 0; i < w * h; i++) {
    if (fields.landBinary[i] === 1) {
      heightMap[i] = 0.08 + fields.elevation[i] * 0.92;
    } else {
      const shelf = 1.0 - smoothstep(0, 18, fields.oceanDist[i]);
      heightMap[i] = shelf * 0.035;
    }
  }

  for (let y = 0; y < h; y++) {
    const row = y * w;
    const yu = Math.max(0, y - 1) * w;
    const yd = Math.min(h - 1, y + 1) * w;
    const latRad = THREE.MathUtils.degToRad(90 - ((y + 0.5) / h) * 180);
    const cosScale = Math.max(0.28, Math.cos(latRad));

    for (let x = 0; x < w; x++) {
      const xl = (x - 1 + w) % w;
      const xr = (x + 1) % w;
      const idx = row + x;

      // Sobel-like slope for crisp mountain relief shading
      const hL = heightMap[row + xl];
      const hR = heightMap[row + xr];
      const hU = heightMap[yu + x];
      const hD = heightMap[yd + x];

      const strength = fields.landBinary[idx] === 1 ? 6.2 : 1.5;
      let nx = (-(hR - hL) * strength) / cosScale;
      let ny = (hD - hU) * strength; // +Y points North (upwards in SphereGeometry tangent space)
      let nz = 1.0;
      const invLen = 1.0 / Math.sqrt(nx * nx + ny * ny + nz * nz);
      nx *= invLen;
      ny *= invLen;
      nz *= invLen;

      const o = idx * 4;
      normBytes[o] = Math.round((nx * 0.5 + 0.5) * 255);
      normBytes[o + 1] = Math.round((ny * 0.5 + 0.5) * 255);
      normBytes[o + 2] = Math.round((nz * 0.5 + 0.5) * 255);
      normBytes[o + 3] = 255;

      // Packed Data Map: R=roughness, G=landMask, B=elevation
      const isLand = fields.landBinary[idx] === 1;
      const elev = fields.elevation[idx];
      let rough: number;
      if (!isLand) {
        const shelfT = 1.0 - smoothstep(0, 14, fields.oceanDist[idx]);
        rough = 0.28 + shelfT * 0.14; // silky ocean, soft shelf
      } else if (fields.greenlandMask[idx] === 1 || elev > 0.72) {
        rough = 0.58; // cool pearlescent snow & glacier
      } else {
        rough = 0.89; // velvety matte gouache/paper terrain
      }

      dataBytes[o] = Math.round(rough * 255);
      dataBytes[o + 1] = isLand ? 255 : 0;
      dataBytes[o + 2] = Math.round(elev * 255);
      dataBytes[o + 3] = 255;
    }
  }

  const normalMap = new THREE.DataTexture(normBytes, w, h, THREE.RGBAFormat);
  normalMap.colorSpace = THREE.NoColorSpace;
  normalMap.flipY = true; // Align directly with CanvasTexture (top row = North Pole)
  normalMap.wrapS = THREE.RepeatWrapping;
  normalMap.wrapT = THREE.ClampToEdgeWrapping;
  normalMap.magFilter = THREE.LinearFilter;
  normalMap.minFilter = THREE.LinearMipmapLinearFilter;
  normalMap.generateMipmaps = true;
  normalMap.anisotropy = Math.min(8, maxAnisotropy);
  normalMap.needsUpdate = true;

  const dataMap = new THREE.DataTexture(dataBytes, w, h, THREE.RGBAFormat);
  dataMap.colorSpace = THREE.NoColorSpace;
  dataMap.flipY = true;
  dataMap.wrapS = THREE.RepeatWrapping;
  dataMap.wrapT = THREE.ClampToEdgeWrapping;
  dataMap.magFilter = THREE.LinearFilter;
  dataMap.minFilter = THREE.LinearMipmapLinearFilter;
  dataMap.generateMipmaps = true;
  dataMap.anisotropy = Math.min(8, maxAnisotropy);
  dataMap.needsUpdate = true;

  cachedNormalMap = normalMap;
  cachedDataMap = dataMap;
  return { normalMap, dataMap };
}

// Crisp gold-leaf urban filament night-light map strictly clipped to 50m land polygons
function ensureNightMap(fields: GeoFields, maxAnisotropy: number): THREE.CanvasTexture {
  if (cachedNightMap) return cachedNightMap;

  const canvas = document.createElement('canvas');
  canvas.width = TEX_W;
  canvas.height = TEX_H;
  const ctx = canvas.getContext('2d')!;
  ctx.fillStyle = '#000000';
  ctx.fillRect(0, 0, TEX_W, TEX_H);

  const rand = seededRandom(20261221);
  ctx.globalCompositeOperation = 'lighter';

  // Draw crisp fine urban filaments & tightly clustered coastal towns along real corridors
  for (const corridor of NIGHT_CORRIDORS) {
    const pts = corridor.points;
    const widthPx = (corridor.width / 360) * TEX_W;

    // 1. Delicate filament road/rail spine (very low warm ambient wash)
    ctx.strokeStyle = `rgba(255, 198, 120, ${(0.08 * corridor.intensity).toFixed(3)})`;
    ctx.lineWidth = Math.max(1.2, widthPx * 0.42);
    ctx.lineCap = 'round';
    ctx.lineJoin = 'round';
    ctx.beginPath();
    pts.forEach(([lat, lon], idx) => {
      const x = lonToX(lon, TEX_W);
      const y = latToY(lat, TEX_H);
      if (idx === 0) ctx.moveTo(x, y);
      else ctx.lineTo(x, y);
    });
    ctx.stroke();

    // 2. Crisp sub-filament inner thread
    ctx.strokeStyle = `rgba(255, 224, 168, ${(0.14 * corridor.intensity).toFixed(3)})`;
    ctx.lineWidth = 0.75;
    ctx.stroke();

    // 3. Hierarchical node clusters & fine town scatter along each segment
    for (let i = 0; i < pts.length; i++) {
      const [latA, lonA] = pts[i];
      const ax = lonToX(lonA, TEX_W);
      const ay = latToY(latA, TEX_H);

      // Tight soft halo (never a giant blurry acne blob!)
      const rHalo = Math.max(3.2, widthPx * 0.52);
      const grad = ctx.createRadialGradient(ax, ay, 0, ax, ay, rHalo);
      grad.addColorStop(0, `rgba(255, 240, 200, ${(0.42 * corridor.intensity).toFixed(3)})`);
      grad.addColorStop(0.35, `rgba(255, 196, 118, ${(0.16 * corridor.intensity).toFixed(3)})`);
      grad.addColorStop(1, 'rgba(255, 160, 75, 0)');
      ctx.fillStyle = grad;
      ctx.beginPath();
      ctx.arc(ax, ay, rHalo, 0, Math.PI * 2);
      ctx.fill();

      // Razor-crisp bright pinpoint center
      ctx.fillStyle = `rgba(255, 248, 225, ${(0.88 * corridor.intensity).toFixed(3)})`;
      ctx.beginPath();
      ctx.arc(ax, ay, 0.95 + corridor.intensity * 0.4, 0, Math.PI * 2);
      ctx.fill();

      // Scatter crisp satellite micro-dots strictly along segment direction
      if (i < pts.length - 1) {
        const [latB, lonB] = pts[i + 1];
        const bx = lonToX(lonB, TEX_W);
        const by = latToY(latB, TEX_H);
        const segSteps = Math.max(6, Math.floor(corridor.density * 0.65));

        for (let k = 0; k < segSteps; k++) {
          const t = rand();
          const spread = (rand() - 0.5) * widthPx * (0.45 + rand() * 0.75);
          const dx = bx - ax;
          const dy = by - ay;
          const segLen = Math.hypot(dx, dy) || 1;
          const px = -dy / segLen;
          const py = dx / segLen;

          const lx = ax + dx * t + px * spread;
          const ly = ay + dy * t + py * spread * 0.85;
          const size = 0.42 + Math.pow(rand(), 2.6) * 0.95;
          const alpha = (0.28 + rand() * 0.6) * corridor.intensity * (1 - Math.abs(spread) / (widthPx * 1.45));
          if (alpha < 0.08) continue;

          // Subtle temperature variation (warm gold ↔ soft ivory)
          const warm = rand() > 0.35;
          ctx.fillStyle = warm
            ? `rgba(255, 212, 138, ${alpha.toFixed(3)})`
            : `rgba(255, 242, 212, ${(alpha * 0.92).toFixed(3)})`;
          ctx.beginPath();
          ctx.arc(lx, ly, size, 0, Math.PI * 2);
          ctx.fill();
        }
      }
    }
  }

  // Strictly mask all city lights to actual 50m land polygons (ZERO lights in ocean!)
  ctx.globalCompositeOperation = 'destination-in';
  ctx.drawImage(fields.landMaskTexCanvas, 0, 0, TEX_W, TEX_H);

  // Add subtle faint coastal glow on a dark composite backing
  const finalCanvas = document.createElement('canvas');
  finalCanvas.width = TEX_W;
  finalCanvas.height = TEX_H;
  const fCtx = finalCanvas.getContext('2d')!;
  fCtx.fillStyle = '#000000';
  fCtx.fillRect(0, 0, TEX_W, TEX_H);
  fCtx.drawImage(canvas, 0, 0);

  const tex = new THREE.CanvasTexture(finalCanvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.wrapS = THREE.RepeatWrapping;
  tex.wrapT = THREE.ClampToEdgeWrapping;
  tex.anisotropy = Math.min(8, maxAnisotropy);
  tex.needsUpdate = true;

  cachedNightMap = tex;
  return tex;
}

// Build painterly gouache/watercolor natural biome & bathymetric Day Map
function buildDayMapCanvas(fields: GeoFields, palette: StylePalette): HTMLCanvasElement {
  const canvas = document.createElement('canvas');
  canvas.width = TEX_W;
  canvas.height = TEX_H;
  const ctx = canvas.getContext('2d')!;
  const img = ctx.createImageData(TEX_W, TEX_H);
  const data = img.data;

  // Parse palette once
  const cAbyss = hexToRgb(palette.oceanAbyss);
  const cDeep = hexToRgb(palette.oceanDeep);
  const cMid = hexToRgb(palette.oceanMid);
  const cShallow = hexToRgb(palette.oceanShallow);
  const cShelf = hexToRgb(palette.oceanShelf);

  const cRain = hexToRgb(palette.biomeRainforest);
  const cTemp = hexToRgb(palette.biomeTemperate);
  const cBoreal = hexToRgb(palette.biomeBoreal);
  const cSav = hexToRgb(palette.biomeSavanna);
  const cDes = hexToRgb(palette.biomeDesert);
  const cCan = hexToRgb(palette.biomeCanyon);
  const cTun = hexToRgb(palette.biomeTundra);
  const cAlp = hexToRgb(palette.biomeAlpine);
  const cSnow = hexToRgb(palette.biomeSnow);
  const cIce = hexToRgb(palette.biomeIce);

  // Fill pixel-level painterly biomes & ocean bathymetry smoothly from 1024x512 fields
  for (let y = 0; y < TEX_H; y++) {
    const v = (y + 0.5) / TEX_H;
    const lat = 90 - v * 180;
    const absLat = Math.abs(lat);
    const latFactor = Math.min(1, absLat / 90);

    for (let x = 0; x < TEX_W; x++) {
      const u = (x + 0.5) / TEX_W;
      const idxF = (y >> 1) * FIELD_W + (x >> 1);
      const isLand = fields.landBinary[idxF] === 1;
      const oDist = sampleField(fields.oceanDist, u, v, FIELD_W, FIELD_H);
      const elev = sampleField(fields.elevation, u, v, FIELD_W, FIELD_H);
      const aridW = sampleField(fields.arid, u, v, FIELD_W, FIELD_H);
      const rainW = sampleField(fields.rainforest, u, v, FIELD_W, FIELD_H);
      const nMod = sampleField(fields.noiseDetail, u, v, FIELD_W, FIELD_H);
      const ice = fields.greenlandMask[idxF] === 1;

      let rgb: RGB;
      if (!isLand) {
        // Hand-painted sunlit cerulean ocean with lush creamy-white coastal foam bloom
        const foamCore = Math.pow(1.0 - smoothstep(0, 11.5, oDist), 1.6);
        const shelfHalo = Math.pow(1.0 - smoothstep(2, 26, oDist), 1.35);
        const shallowT = 1.0 - smoothstep(8, 48, oDist);
        const polarMist = smoothstep(68, 88, absLat) * 0.08;

        rgb = mixRgb(cAbyss, cDeep, smoothstep(0.18, 0.85, nMod));
        rgb = mixRgb(rgb, cMid, Math.pow(1.0 - Math.min(1, oDist / 64), 1.25) * 0.88);
        rgb = mixRgb(rgb, cShallow, shallowT * 0.72);
        // Creamy misty white glow blooming softly outward around every coast & island
        rgb = mixRgb(rgb, cShelf, shelfHalo * 0.62 * palette.coastFoamAlpha);
        rgb = mixRgb(rgb, cShelf, foamCore * 0.86 * palette.coastFoamAlpha);
        // Subtle cool tint near high-latitude seas without washing out to grey
        rgb = mixRgb(rgb, cIce, polarMist);
      } else if (ice) {
        rgb = mixRgb(cIce, cSnow, smoothstep(0.28, 0.62, elev) * 0.78 + nMod * 0.16);
      } else {
        // Wet-on-wet watercolor biome washes (no sharp lines!)
        const wobbleLat = absLat + (nMod - 0.5) * 14.0;
        let base: RGB;
        if (wobbleLat < 16) {
          base = mixRgb(cRain, cSav, smoothstep(0.32, 0.78, nMod) * 0.68);
        } else if (wobbleLat < 34) {
          base = mixRgb(cSav, cTemp, smoothstep(0.26, 0.74, nMod) * 0.78);
        } else if (wobbleLat < 56) {
          base = mixRgb(cTemp, cBoreal, smoothstep(34, 56, wobbleLat) * 0.82 + (nMod - 0.5) * 0.25);
        } else if (wobbleLat < 70) {
          base = mixRgb(cBoreal, cTun, smoothstep(54, 70, wobbleLat) * 0.85);
        } else {
          base = mixRgb(cTun, cSnow, smoothstep(66, 80, wobbleLat));
        }

        // Lush forest belts (Amazon, Congo, SE Asia, Fiordland)
        base = mixRgb(base, cRain, rainW * 0.82);

        // Buttery parchment sand deserts (Sahara, Arabia, Gobi, Outback) with soft watercolor edge
        const warmDesert = mixRgb(cDes, cCan, smoothstep(0.55, 0.92, nMod) * 0.28);
        base = mixRgb(base, warmDesert, smoothstep(0.12, 0.72, aridW) * 0.96);

        // Earthy taupe watercolor mountain washes (Himalayas, Tibet, Zagros, Alps, Andes, Rockies)
        if (elev > 0.36) {
          const rockMix = mixRgb(cCan, cAlp, smoothstep(0.36, 0.68, elev));
          base = mixRgb(base, rockMix, smoothstep(0.36, 0.62, elev) * 0.86);
        }
        // Soft dusty-white snow caps on highest peaks & far north
        const snowLine = 0.74 - latFactor * 0.26;
        if (elev > snowLine - 0.12) {
          base = mixRgb(base, cSnow, smoothstep(snowLine - 0.1, snowLine + 0.14, elev) * 0.9);
        }

        // Gentle watercolor pigment wash variation
        const tint = (nMod - 0.5) * 14;
        rgb = {
          r: Math.max(0, Math.min(255, base.r + tint)),
          g: Math.max(0, Math.min(255, base.g + tint * 0.95)),
          b: Math.max(0, Math.min(255, base.b + tint * 0.85)),
        };
      }

      const o = (y * TEX_W + x) * 4;
      data[o] = rgb.r;
      data[o + 1] = rgb.g;
      data[o + 2] = rgb.b;
      data[o + 3] = 255;
    }
  }
  ctx.putImageData(img, 0, 0);

  // Optional faint graticule (disabled in pure storybook watercolor modes)
  if (!palette.graticuleColor.endsWith(', 0.0)') && !palette.graticuleColor.endsWith(', 0)')) {
    ctx.save();
    ctx.strokeStyle = palette.graticuleColor;
    ctx.lineWidth = 0.8;
    ctx.beginPath();
    for (let lat = -60; lat <= 60; lat += 30) {
      const yy = latToY(lat, TEX_H);
      ctx.moveTo(0, yy);
      ctx.lineTo(TEX_W, yy);
    }
    for (let lon = -150; lon <= 180; lon += 30) {
      const xx = lonToX(lon, TEX_W);
      ctx.moveTo(xx, 0);
      ctx.lineTo(xx, TEX_H);
    }
    ctx.stroke();
    ctx.restore();
  }

  // Optional internal seams (hidden in starlight/paper for seamless storybook geography)
  if (!palette.borderColor.endsWith(', 0.0)') && !palette.borderColor.endsWith(', 0)')) {
    ctx.strokeStyle = palette.borderColor;
    ctx.lineWidth = 0.7;
    ctx.lineJoin = 'round';
    ctx.beginPath();
    traceGeometry(ctx, countryBordersMesh as unknown as Geometry, TEX_W, TEX_H);
    ctx.stroke();
  }

  // Soft watercolor coast foam rim + whisper-light edge wash (no harsh black outlines!)
  ctx.save();
  ctx.lineJoin = 'round';
  ctx.strokeStyle = `rgba(242, 249, 250, ${(0.55 * palette.coastFoamAlpha).toFixed(2)})`;
  ctx.lineWidth = 3.2;
  ctx.beginPath();
  traceGeometry(ctx, coastlinesMesh as unknown as Geometry, TEX_W, TEX_H);
  ctx.stroke();

  ctx.strokeStyle = palette.coastInkColor;
  ctx.lineWidth = 0.9;
  ctx.stroke();
  ctx.restore();

  // Tactile hand-painted vertical brush dabs + cold-pressed watercolor paper grain
  const brushCanvas = document.createElement('canvas');
  brushCanvas.width = 256;
  brushCanvas.height = 256;
  const bCtx = brushCanvas.getContext('2d')!;
  const bImg = bCtx.createImageData(256, 256);
  const bRand = seededRandom(55109);
  for (let i = 0; i < bImg.data.length; i += 4) {
    const v = Math.floor(118 + bRand() * 24);
    bImg.data[i] = v;
    bImg.data[i + 1] = v;
    bImg.data[i + 2] = v - 2;
    bImg.data[i + 3] = 18;
  }
  bCtx.putImageData(bImg, 0, 0);

  // Subtle hand-painted grass/forest pencil strokes (echoes reference Image 1/2 texture!)
  for (let k = 0; k < 220; k++) {
    const sx = bRand() * 256;
    const sy = bRand() * 256;
    const len = 3 + bRand() * 7;
    bCtx.strokeStyle = bRand() > 0.5 ? 'rgba(255,255,255,0.06)' : 'rgba(60,90,45,0.05)';
    bCtx.lineWidth = 0.8 + bRand() * 1.1;
    bCtx.beginPath();
    bCtx.moveTo(sx, sy);
    bCtx.lineTo(sx + (bRand() - 0.5) * 2.2, sy - len);
    bCtx.stroke();
  }

  const pattern = ctx.createPattern(brushCanvas, 'repeat');
  if (pattern) {
    ctx.globalCompositeOperation = 'soft-light';
    ctx.fillStyle = pattern;
    ctx.fillRect(0, 0, TEX_W, TEX_H);
    ctx.globalCompositeOperation = 'source-over';
  }

  return canvas;
}

export function getGlobeTextures(
  styleId: GlobeStyleId,
  maxAnisotropy: number
): GlobeTextureBundle {
  const fields = ensureGeoFields();
  const { normalMap, dataMap } = ensureSurfaceMaps(fields, maxAnisotropy);
  const nightMap = ensureNightMap(fields, maxAnisotropy);

  let dayMap = styleDayCache.get(styleId);
  if (!dayMap) {
    const palette = GLOBE_STYLES[styleId];
    const dayCanvas = buildDayMapCanvas(fields, palette);
    dayMap = new THREE.CanvasTexture(dayCanvas);
    dayMap.colorSpace = THREE.SRGBColorSpace;
    dayMap.wrapS = THREE.RepeatWrapping;
    dayMap.wrapT = THREE.ClampToEdgeWrapping;
    dayMap.anisotropy = Math.min(8, maxAnisotropy);
    dayMap.needsUpdate = true;
    styleDayCache.set(styleId, dayMap);
  }

  return {
    dayMap,
    normalMap,
    dataMap,
    nightMap,
    dispose: () => {
      // Managed explicitly on unmount via disposeAllGlobeTextures()
    },
  };
}

export function disposeAllGlobeTextures(): void {
  styleDayCache.forEach((tex) => tex.dispose());
  styleDayCache.clear();
  if (cachedNormalMap) {
    cachedNormalMap.dispose();
    cachedNormalMap = null;
  }
  if (cachedDataMap) {
    cachedDataMap.dispose();
    cachedDataMap = null;
  }
  if (cachedNightMap) {
    cachedNightMap.dispose();
    cachedNightMap = null;
  }
  cachedFields = null;
}
