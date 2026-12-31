import * as THREE from 'three';
import type { SharedEarthUniforms } from './shaders';
import { createTilePatchMaterial } from './shaders';
import type { GlobeStyleId, TileSourceConfig } from './styles';
import { GLOBE_STYLES } from './styles';
import { latLonToVec3 } from './textureBuilder';
import {
  getOpenFreeMapTileTemplate,
  renderOpenFreeMapTileToCanvas,
} from './vectorTileCanvas';

const MAX_MERC_LAT = 85.0511287798;
const MAX_CONCURRENT = 6;
const MAX_CACHE_TILES = 340;
const MAX_OVERLAY_TILES = 180;

function tileYToLat(y: number, z: number): number {
  const n = Math.PI - (2 * Math.PI * y) / (1 << z);
  return (180 / Math.PI) * Math.atan(0.5 * (Math.exp(n) - Math.exp(-n)));
}

function latToTileYFloat(lat: number, z: number): number {
  const clamped = Math.max(-MAX_MERC_LAT, Math.min(MAX_MERC_LAT, lat));
  const rad = (clamped * Math.PI) / 180;
  return ((1 - Math.log(Math.tan(rad) + 1 / Math.cos(rad)) / Math.PI) / 2) * (1 << z);
}

function buildSphericalTileGeometry(
  z: number,
  x: number,
  y: number,
  radius: number
): THREE.BufferGeometry {
  const segs =
    z <= 2 ? 32 : z === 3 ? 18 : z === 4 ? 10 : z === 5 ? 8 : z <= 7 ? 6 : 4;
  const n = 1 << z;
  const lonMin = (x / n) * 360 - 180;
  const lonMax = ((x + 1) / n) * 360 - 180;

  const positions: number[] = [];
  const normals: number[] = [];
  const uvs: number[] = [];
  const eqUvs: number[] = [];
  const indices: number[] = [];
  const v = new THREE.Vector3();

  for (let iy = 0; iy <= segs; iy++) {
    const ty = iy / segs; // 0 = South edge, 1 = North edge
    const mercY = y + (1 - ty);
    const lat = tileYToLat(mercY, z);
    const eqV = (lat + 90) / 180;

    for (let ix = 0; ix <= segs; ix++) {
      const tx = ix / segs; // 0 = West edge, 1 = East edge
      const lon = lonMin + (lonMax - lonMin) * tx;
      const eqU = (lon + 180) / 360;

      latLonToVec3(lat, lon, radius, v);
      positions.push(v.x, v.y, v.z);
      v.normalize();
      normals.push(v.x, v.y, v.z);
      uvs.push(tx, ty);
      eqUvs.push(eqU, eqV);
    }
  }

  const row = segs + 1;
  for (let iy = 0; iy < segs; iy++) {
    for (let ix = 0; ix < segs; ix++) {
      const a = iy * row + ix;
      const b = a + 1;
      const c = a + row + 1;
      const d = a + row;
      // Outward-facing CCW winding
      indices.push(a, b, c);
      indices.push(a, c, d);
    }
  }

  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  geo.setAttribute('normal', new THREE.Float32BufferAttribute(normals, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uvs, 2));
  geo.setAttribute('aEqUv', new THREE.Float32BufferAttribute(eqUvs, 2));
  geo.setIndex(indices);
  return geo;
}

function getCameraTargetZoom(camDist: number, minZoom: number, maxZoom: number, bias = 0): number {
  let z = 2;
  if (camDist < 1.15) z = 12;
  else if (camDist < 1.21) z = 11;
  else if (camDist < 1.29) z = 10;
  else if (camDist < 1.40) z = 9;
  else if (camDist < 1.56) z = 8;
  else if (camDist < 1.78) z = 7;
  else if (camDist < 2.08) z = 6;
  else if (camDist < 2.48) z = 5;
  else if (camDist < 3.00) z = 4;
  else if (camDist < 3.62) z = 3;
  else z = 2;
  return Math.max(minZoom, Math.min(maxZoom, z + bias));
}

function getZoomConeAndSpan(z: number): { visibleCos: number; spanX: number; spanY: number } {
  if (z >= 11) return { visibleCos: 0.992, spanX: 2, spanY: 2 };
  if (z >= 9) return { visibleCos: 0.975, spanX: 2, spanY: 2 };
  if (z >= 7) return { visibleCos: 0.92, spanX: 3, spanY: 2 };
  if (z === 6) return { visibleCos: 0.85, spanX: 3, spanY: 3 };
  if (z === 5) return { visibleCos: 0.72, spanX: 3, spanY: 3 };
  if (z === 4) return { visibleCos: 0.52, spanX: 4, spanY: 3 };
  return { visibleCos: 0.16, spanX: 4, spanY: 3 };
}

function getCameraLatLon(camDir: THREE.Vector3): { lat: number; lon: number } {
  const ny = THREE.MathUtils.clamp(camDir.y, -1, 1);
  const lat = 90 - THREE.MathUtils.radToDeg(Math.acos(ny));
  let lon = THREE.MathUtils.radToDeg(Math.atan2(camDir.z, -camDir.x)) - 180;
  if (lon < -180) lon += 360;
  if (lon > 180) lon -= 360;
  return { lat, lon };
}

interface TileEntry {
  key: string;
  styleId: GlobeStyleId;
  role: 'p' | 'f';
  z: number;
  x: number;
  y: number;
  mesh: THREE.Mesh;
  mat: THREE.ShaderMaterial;
  geo: THREE.BufferGeometry;
  texture: THREE.Texture;
  opacity: number;
  lastUsed: number;
}

function makeKey(
  styleId: GlobeStyleId,
  role: 'p' | 'f',
  z: number,
  x: number,
  y: number
): string {
  return `${styleId}/${role}/${z}/${x}/${y}`;
}

function makeTileUrl(urlTemplate: string, z: number, x: number, y: number): string {
  return urlTemplate
    .replace('{z}', String(z))
    .replace('{x}', String(x))
    .replace('{y}', String(y));
}

export interface SphericalTileLayer {
  group: THREE.Group;
  setStyle: (styleId: GlobeStyleId) => void;
  update: (camera: THREE.Camera, delta: number, nowMs: number) => void;
  getActiveLoadingCount: () => number;
  getCurrentZoom: () => number;
  dispose: () => void;
}

const _camDir = new THREE.Vector3();
const _tileCenter = new THREE.Vector3();

/**
 * Multi-LOD Web Mercator Spherical Tile Streaming Engine (z = 2..12).
 * Streams real open-source XYZ map tiles onto curved spherical patches sharing the
 * exact same GLSL lighting uniforms as the base Earth sphere.
 */
export function createSphericalTileLayer(
  earthRadius: number,
  sharedUniforms: SharedEarthUniforms,
  maxAnisotropy: number,
  initialStyleId: GlobeStyleId
): SphericalTileLayer {
  const group = new THREE.Group();
  let currentStyle: GlobeStyleId = initialStyleId;
  let lastEvalMs = -1000;
  let currentZoom = 2;

  const tileCache = new Map<string, TileEntry>();
  const inFlight = new Set<string>();
  const failedAt = new Map<string, number>();
  let activeCount = 0;
  let desiredKeys = new Set<string>();

  function evictIfNeeded(): void {
    if (tileCache.size <= MAX_CACHE_TILES) return;
    const entries = Array.from(tileCache.values())
      .filter((e) => !desiredKeys.has(e.key) || e.styleId !== currentStyle)
      .sort((a, b) => a.lastUsed - b.lastUsed);

    while (tileCache.size > MAX_CACHE_TILES && entries.length > 0) {
      const victim = entries.shift()!;
      group.remove(victim.mesh);
      victim.geo.dispose();
      victim.mat.dispose();
      victim.texture.dispose();
      tileCache.delete(victim.key);
    }
  }

  function mountTileTexture(
    key: string,
    styleId: GlobeStyleId,
    role: 'p' | 'f',
    z: number,
    x: number,
    y: number,
    tex: THREE.Texture
  ): void {
    tex.colorSpace = THREE.SRGBColorSpace;
    tex.wrapS = THREE.ClampToEdgeWrapping;
    tex.wrapT = THREE.ClampToEdgeWrapping;
    tex.magFilter = THREE.LinearFilter;
    tex.minFilter = THREE.LinearMipmapLinearFilter;
    tex.generateMipmaps = true;
    tex.anisotropy = Math.min(8, maxAnisotropy);
    tex.needsUpdate = true;

    // Clearance: z=2 -> 1.00216 (min chord 1.00156 > 1.0), z=12 -> 1.00396
    // Role 'p' sits slightly above 'f' even at matching zoom levels
    const roleBump = role === 'p' ? 0.00008 : 0.0;
    const rPatch = earthRadius + 0.0018 + z * 0.00018 + roleBump;
    const geo = buildSphericalTileGeometry(z, x, y, rPatch);
    const source = GLOBE_STYLES[styleId].tileSource;
    const activeTpl = role === 'f' ? source.fallbackUrlTemplate ?? '' : source.urlTemplate;
    let overrides = undefined;
    if (styleId === 'ne2') {
      // Classic warm hand-tinted Natural Earth II (buttery desert + sunlit cerulean)
      overrides = {
        sat: 1.55,
        con: 1.55,
        bri: 0.88,
        pivot: 0.78,
        replaceWhiteOcean: true,
        seaDeep: '#4aa8d1',
        seaMid: '#69c2e0',
        seaShelf: '#e3f5f7',
      };
    } else if (activeTpl.includes('natural_earth_2')) {
      overrides = { sat: 1.55, con: 1.55, bri: 0.88, pivot: 0.78, replaceWhiteOcean: true };
    } else if (role === 'p' && source.kind === 'openfreemap-vector') {
      overrides = { sat: 1.08, con: 1.04, bri: 0.93, pivot: 0.5, replaceWhiteOcean: false };
    }
    const mat = createTilePatchMaterial(sharedUniforms, tex, overrides);
    const mesh = new THREE.Mesh(geo, mat);
    mesh.renderOrder = 2 + (z - 1) * 0.06 + (role === 'p' ? 0.03 : 0.0);
    mesh.visible = styleId === currentStyle && desiredKeys.has(key);
    group.add(mesh);

    tileCache.set(key, {
      key,
      styleId,
      role,
      z,
      x,
      y,
      mesh,
      mat,
      geo,
      texture: tex,
      opacity: 0,
      lastUsed: performance.now(),
    });
    evictIfNeeded();
  }

  function requestTile(
    styleId: GlobeStyleId,
    role: 'p' | 'f',
    z: number,
    x: number,
    y: number
  ): void {
    const key = makeKey(styleId, role, z, x, y);
    if (tileCache.has(key) || inFlight.has(key)) return;
    if (activeCount >= MAX_CONCURRENT) return;

    const prevFail = failedAt.get(key);
    if (prevFail && performance.now() - prevFail < 30000) return;

    const source: TileSourceConfig = GLOBE_STYLES[styleId].tileSource;
    const isVector = role === 'p' && source.kind === 'openfreemap-vector';
    const template =
      role === 'f' ? source.fallbackUrlTemplate ?? source.urlTemplate : source.urlTemplate;

    inFlight.add(key);
    activeCount++;

    if (isVector) {
      let settled = false;
      const controller = new AbortController();
      const timeoutId = source.timeoutMs
        ? window.setTimeout(() => {
            if (settled) return;
            settled = true;
            controller.abort();
            inFlight.delete(key);
            activeCount = Math.max(0, activeCount - 1);
            failedAt.set(key, performance.now());
          }, source.timeoutMs)
        : null;

      getOpenFreeMapTileTemplate()
        .then((liveTpl) => {
          const url = makeTileUrl(liveTpl, z, x, y);
          return fetch(url, { signal: controller.signal });
        })
        .then((res) => {
          if (!res.ok) throw new Error(`HTTP ${res.status}`);
          return res.arrayBuffer();
        })
        .then((buf) => {
          if (settled) return;
          settled = true;
          if (timeoutId !== null) window.clearTimeout(timeoutId);
          inFlight.delete(key);
          activeCount = Math.max(0, activeCount - 1);
          const canvas = renderOpenFreeMapTileToCanvas(buf, 512);
          const tex = new THREE.CanvasTexture(canvas);
          mountTileTexture(key, styleId, role, z, x, y, tex);
        })
        .catch(() => {
          if (settled) return;
          settled = true;
          if (timeoutId !== null) window.clearTimeout(timeoutId);
          inFlight.delete(key);
          activeCount = Math.max(0, activeCount - 1);
          failedAt.set(key, performance.now());
        });
      return;
    }

    const url = makeTileUrl(template, z, x, y);
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.decoding = 'async';

    let settled = false;
    let timeoutId: number | null = null;
    if (source.timeoutMs) {
      timeoutId = window.setTimeout(() => {
        if (settled) return;
        settled = true;
        img.src = '';
        inFlight.delete(key);
        activeCount = Math.max(0, activeCount - 1);
        failedAt.set(key, performance.now());
      }, source.timeoutMs);
    }

    const cleanup = () => {
      if (timeoutId !== null) window.clearTimeout(timeoutId);
      inFlight.delete(key);
      activeCount = Math.max(0, activeCount - 1);
    };

    img.onload = () => {
      if (settled) return;
      settled = true;
      cleanup();

      const tex = new THREE.Texture(img);
      mountTileTexture(key, styleId, role, z, x, y, tex);
    };

    img.onerror = () => {
      if (settled) return;
      settled = true;
      cleanup();
      failedAt.set(key, performance.now());
    };

    img.src = url;
  }

  function queueTilesForLevel(
    role: 'p' | 'f',
    z: number,
    camLat: number,
    camLon: number,
    nextDesired: Set<string>,
    queue: Array<{ role: 'p' | 'f'; z: number; x: number; y: number; distScore: number }>,
    priorityBias: number,
    expandCone = false
  ): void {
    const n = 1 << z;
    if (z <= 2) {
      for (let y = 0; y < n; y++) {
        const latMid = tileYToLat(y + 0.5, z);
        for (let x = 0; x < n; x++) {
          const lonMid = ((x + 0.5) / n) * 360 - 180;
          latLonToVec3(latMid, lonMid, 1, _tileCenter);
          const dot = _tileCenter.dot(_camDir);
          if (dot > -0.25) {
            const key = makeKey(currentStyle, role, z, x, y);
            nextDesired.add(key);
            queue.push({ role, z, x, y, distScore: (1 - dot) + priorityBias });
          }
        }
      }
      return;
    }

    const { visibleCos, spanX, spanY } = getZoomConeAndSpan(z);
    const cosLimit = expandCone ? visibleCos - 0.14 : visibleCos;
    const cx = Math.floor(((camLon + 180) / 360) * n);
    const cy = Math.floor(latToTileYFloat(camLat, z));

    for (let dy = -spanY; dy <= spanY; dy++) {
      const ty = cy + dy;
      if (ty < 0 || ty >= n) continue;
      const latMid = tileYToLat(ty + 0.5, z);
      for (let dx = -spanX; dx <= spanX; dx++) {
        const tx = ((cx + dx) % n + n) % n;
        const lonMid = ((tx + 0.5) / n) * 360 - 180;
        latLonToVec3(latMid, lonMid, 1, _tileCenter);
        const dot = _tileCenter.dot(_camDir);
        if (dot > cosLimit) {
          const key = makeKey(currentStyle, role, z, tx, ty);
          nextDesired.add(key);
          queue.push({ role, z, x: tx, y: ty, distScore: (1 - dot) + priorityBias });
        }
      }
    }
  }

  function evaluateNeededTiles(camera: THREE.Camera, nowMs: number): void {
    const source = GLOBE_STYLES[currentStyle].tileSource;
    const camDist = camera.position.length();
    const hasFallback = Boolean(source.fallbackUrlTemplate);
    const globalMinZ = hasFallback ? source.fallbackMinZoom ?? 2 : source.minZoom;
    const targetZ = getCameraTargetZoom(camDist, globalMinZ, source.maxZoom, source.zoomBias);
    currentZoom = targetZ;

    _camDir.copy(camera.position).normalize();
    const { lat: camLat, lon: camLon } = getCameraLatLon(_camDir);
    const nextDesired = new Set<string>();
    const queue: Array<{ role: 'p' | 'f'; z: number; x: number; y: number; distScore: number }> = [];

    if (hasFallback) {
      const fbMin = source.fallbackMinZoom ?? 2;
      const fbMax = source.fallbackMaxZoom ?? Math.max(fbMin, source.minZoom - 1);

      // Always keep visible hemisphere covered by low-zoom fallback base
      queueTilesForLevel('f', fbMin, camLat, camLon, nextDesired, queue, 0);

      if (targetZ < source.minZoom) {
        // Still in fallback zoom range: stream crisp fallback tiles
        if (targetZ > fbMin) {
          const prev = Math.max(fbMin + 1, targetZ - 1);
          const fbLevels = Array.from(new Set([prev, Math.min(fbMax, targetZ)]));
          for (const z of fbLevels) {
            queueTilesForLevel('f', z, camLat, camLon, nextDesired, queue, (z - fbMin) * 0.03, z === prev);
          }
        }
      } else {
        // Primary zoom reached: keep fallbackMax underneath if primary has transparent areas
        if (source.isOverlayOnFallback) {
          queueTilesForLevel('f', fbMax, camLat, camLon, nextDesired, queue, 0.02, true);
        }
        const startZ = Math.max(source.minZoom, targetZ - 1);
        const primaryLevels =
          startZ - source.minZoom >= 3
            ? [Math.floor((source.minZoom + startZ) / 2), startZ, targetZ]
            : [startZ, targetZ];
        for (const z of Array.from(new Set(primaryLevels))) {
          queueTilesForLevel('p', z, camLat, camLon, nextDesired, queue, 0.12 + (z - source.minZoom) * 0.04, z === startZ);
        }
      }
    } else {
      const baseZ = source.minZoom;
      queueTilesForLevel('p', baseZ, camLat, camLon, nextDesired, queue, 0);

      if (targetZ > baseZ) {
        const startZ = Math.max(baseZ + 1, targetZ - 1);
        const levels =
          startZ - baseZ >= 3
            ? [Math.floor((baseZ + startZ) / 2), startZ, targetZ]
            : [startZ, targetZ];
        for (const z of Array.from(new Set(levels))) {
          queueTilesForLevel('p', z, camLat, camLon, nextDesired, queue, (z - baseZ) * 0.04, z === startZ);
        }
      }
    }

    desiredKeys = nextDesired;
    queue.sort((a, b) => a.distScore - b.distScore);

    for (let i = 0; i < queue.length; i++) {
      const q = queue[i];
      const key = makeKey(currentStyle, q.role, q.z, q.x, q.y);
      const cached = tileCache.get(key);
      if (cached) {
        cached.lastUsed = nowMs;
      } else if (activeCount < MAX_CONCURRENT) {
        requestTile(currentStyle, q.role, q.z, q.x, q.y);
      }
    }
  }

  return {
    group,
    setStyle: (styleId: GlobeStyleId) => {
      if (currentStyle === styleId) return;
      currentStyle = styleId;
      lastEvalMs = -1000;
      tileCache.forEach((entry) => {
        if (entry.styleId !== currentStyle) {
          entry.mesh.visible = false;
        }
      });
    },
    update: (camera: THREE.Camera, delta: number, nowMs: number) => {
      if (nowMs - lastEvalMs > 160) {
        lastEvalMs = nowMs;
        evaluateNeededTiles(camera, nowMs);
      }

      const fadeStep = 1 - Math.exp(-8.5 * delta);
      tileCache.forEach((entry) => {
        const shouldShow = entry.styleId === currentStyle && desiredKeys.has(entry.key);
        if (shouldShow) {
          entry.mesh.visible = true;
          entry.opacity = THREE.MathUtils.lerp(entry.opacity, 1.0, fadeStep);
          entry.mat.uniforms.uOpacity.value = entry.opacity > 0.995 ? 1.0 : entry.opacity;
          entry.lastUsed = nowMs;
        } else if (entry.styleId !== currentStyle) {
          entry.mesh.visible = false;
          entry.opacity = 0;
          entry.mat.uniforms.uOpacity.value = 0;
        } else {
          entry.opacity = THREE.MathUtils.lerp(entry.opacity, 0.0, fadeStep);
          if (entry.opacity < 0.02) {
            entry.mesh.visible = false;
            entry.opacity = 0;
          }
          entry.mat.uniforms.uOpacity.value = entry.opacity;
        }
      });
    },
    getActiveLoadingCount: () => activeCount,
    getCurrentZoom: () => currentZoom,
    dispose: () => {
      tileCache.forEach((entry) => {
        group.remove(entry.mesh);
        entry.geo.dispose();
        entry.mat.dispose();
        entry.texture.dispose();
      });
      tileCache.clear();
    },
  };
}

interface OverlayTileEntry {
  key: string;
  urlTemplate: string;
  z: number;
  mesh: THREE.Mesh;
  mat: THREE.MeshBasicMaterial;
  geo: THREE.BufferGeometry;
  texture: THREE.Texture;
  opacity: number;
  lastUsed: number;
}

export interface OverlayTileLayer {
  group: THREE.Group;
  setConfig: (urlTemplate: string | undefined, enabled: boolean, opacityMultiplier?: number) => void;
  update: (camera: THREE.Camera, delta: number, nowMs: number) => void;
  dispose: () => void;
}

/**
 * Unlit transparent PNG32 spherical overlay tile layer used for official Esri
 * boundaries/places labels and transportation/road networks.
 * Keeps crisp typography & road lines free from relief darkening or color grading.
 */
export function createOverlayTileLayer(
  baseOffsetRadius: number,
  renderOrderBase: number,
  maxAnisotropy: number,
  minZoom = 2,
  maxZoom = 12
): OverlayTileLayer {
  const group = new THREE.Group();
  let currentTemplate: string | undefined;
  let enabled = false;
  let targetOpacity = 1.0;
  let lastEvalMs = -1000;

  const cache = new Map<string, OverlayTileEntry>();
  const inFlight = new Set<string>();
  const failedAt = new Map<string, number>();
  let activeCount = 0;
  let desiredKeys = new Set<string>();

  function evict(): void {
    if (cache.size <= MAX_OVERLAY_TILES) return;
    const entries = Array.from(cache.values())
      .filter((e) => !desiredKeys.has(e.key) || e.urlTemplate !== currentTemplate)
      .sort((a, b) => a.lastUsed - b.lastUsed);
    while (cache.size > MAX_OVERLAY_TILES && entries.length > 0) {
      const victim = entries.shift()!;
      group.remove(victim.mesh);
      victim.geo.dispose();
      victim.mat.dispose();
      victim.texture.dispose();
      cache.delete(victim.key);
    }
  }

  function request(template: string, z: number, x: number, y: number): void {
    const key = `${template}|${z}/${x}/${y}`;
    if (cache.has(key) || inFlight.has(key) || activeCount >= 5) return;
    const prevFail = failedAt.get(key);
    if (prevFail && performance.now() - prevFail < 30000) return;

    inFlight.add(key);
    activeCount++;
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.decoding = 'async';

    img.onload = () => {
      inFlight.delete(key);
      activeCount = Math.max(0, activeCount - 1);

      const tex = new THREE.Texture(img);
      tex.colorSpace = THREE.SRGBColorSpace;
      tex.wrapS = THREE.ClampToEdgeWrapping;
      tex.wrapT = THREE.ClampToEdgeWrapping;
      tex.magFilter = THREE.LinearFilter;
      tex.minFilter = THREE.LinearMipmapLinearFilter;
      tex.generateMipmaps = true;
      tex.anisotropy = Math.min(8, maxAnisotropy);
      tex.needsUpdate = true;

      const r = baseOffsetRadius + z * 0.00004;
      const geo = buildSphericalTileGeometry(z, x, y, r);
      const mat = new THREE.MeshBasicMaterial({
        map: tex,
        transparent: true,
        opacity: 0,
        depthWrite: false,
        polygonOffset: true,
        polygonOffsetFactor: -1,
        polygonOffsetUnits: -1,
      });
      const mesh = new THREE.Mesh(geo, mat);
      mesh.renderOrder = renderOrderBase + z * 0.02;
      mesh.visible = enabled && currentTemplate === template && desiredKeys.has(key);
      group.add(mesh);

      cache.set(key, {
        key,
        urlTemplate: template,
        z,
        mesh,
        mat,
        geo,
        texture: tex,
        opacity: 0,
        lastUsed: performance.now(),
      });
      evict();
    };

    img.onerror = () => {
      inFlight.delete(key);
      activeCount = Math.max(0, activeCount - 1);
      failedAt.set(key, performance.now());
    };

    img.src = makeTileUrl(template, z, x, y);
  }

  function evaluate(camera: THREE.Camera, nowMs: number): void {
    if (!enabled || !currentTemplate) {
      desiredKeys = new Set();
      return;
    }

    const camDist = camera.position.length();
    // Single crisp target zoom level for transparent label/road overlays (prevents double-text ghosting!)
    const targetZ = getCameraTargetZoom(camDist, minZoom, maxZoom, 0);
    _camDir.copy(camera.position).normalize();
    const nextDesired = new Set<string>();
    const queue: Array<{ x: number; y: number; distScore: number }> = [];

    if (targetZ <= 2) {
      const n = 1 << targetZ;
      for (let y = 0; y < n; y++) {
        const latMid = tileYToLat(y + 0.5, targetZ);
        for (let x = 0; x < n; x++) {
          const lonMid = ((x + 0.5) / n) * 360 - 180;
          latLonToVec3(latMid, lonMid, 1, _tileCenter);
          const dot = _tileCenter.dot(_camDir);
          if (dot > -0.15) {
            nextDesired.add(`${currentTemplate}|${targetZ}/${x}/${y}`);
            queue.push({ x, y, distScore: 1 - dot });
          }
        }
      }
    } else {
      const { lat: camLat, lon: camLon } = getCameraLatLon(_camDir);
      const { visibleCos, spanX, spanY } = getZoomConeAndSpan(targetZ);
      const n = 1 << targetZ;
      const cx = Math.floor(((camLon + 180) / 360) * n);
      const cy = Math.floor(latToTileYFloat(camLat, targetZ));

      for (let dy = -spanY; dy <= spanY; dy++) {
        const ty = cy + dy;
        if (ty < 0 || ty >= n) continue;
        const latMid = tileYToLat(ty + 0.5, targetZ);
        for (let dx = -spanX; dx <= spanX; dx++) {
          const tx = ((cx + dx) % n + n) % n;
          const lonMid = ((tx + 0.5) / n) * 360 - 180;
          latLonToVec3(latMid, lonMid, 1, _tileCenter);
          const dot = _tileCenter.dot(_camDir);
          if (dot > visibleCos) {
            nextDesired.add(`${currentTemplate}|${targetZ}/${tx}/${ty}`);
            queue.push({ x: tx, y: ty, distScore: 1 - dot });
          }
        }
      }
    }

    desiredKeys = nextDesired;
    queue.sort((a, b) => a.distScore - b.distScore);

    for (let i = 0; i < queue.length; i++) {
      const q = queue[i];
      const key = `${currentTemplate}|${targetZ}/${q.x}/${q.y}`;
      const cached = cache.get(key);
      if (cached) {
        cached.lastUsed = nowMs;
      } else if (activeCount < 5) {
        request(currentTemplate, targetZ, q.x, q.y);
      }
    }
  }

  return {
    group,
    setConfig: (urlTemplate, isEnabled, opacityMultiplier = 1.0) => {
      if (currentTemplate !== urlTemplate) {
        currentTemplate = urlTemplate;
        lastEvalMs = -1000;
      }
      if (enabled !== isEnabled) {
        enabled = isEnabled;
        lastEvalMs = -1000;
      }
      targetOpacity = opacityMultiplier;
      group.visible = enabled && Boolean(currentTemplate);
    },
    update: (camera, delta, nowMs) => {
      if (enabled && currentTemplate && nowMs - lastEvalMs > 180) {
        lastEvalMs = nowMs;
        evaluate(camera, nowMs);
      }

      const fadeStep = 1 - Math.exp(-9.0 * delta);
      cache.forEach((entry) => {
        const show =
          enabled && entry.urlTemplate === currentTemplate && desiredKeys.has(entry.key);
        if (show) {
          entry.mesh.visible = true;
          entry.opacity = THREE.MathUtils.lerp(entry.opacity, targetOpacity, fadeStep);
          entry.mat.opacity = entry.opacity;
          entry.lastUsed = nowMs;
        } else {
          entry.opacity = THREE.MathUtils.lerp(entry.opacity, 0, fadeStep);
          if (entry.opacity < 0.02) {
            entry.mesh.visible = false;
            entry.opacity = 0;
          }
          entry.mat.opacity = entry.opacity;
        }
      });
    },
    dispose: () => {
      cache.forEach((entry) => {
        group.remove(entry.mesh);
        entry.geo.dispose();
        entry.mat.dispose();
        entry.texture.dispose();
      });
      cache.clear();
    },
  };
}
