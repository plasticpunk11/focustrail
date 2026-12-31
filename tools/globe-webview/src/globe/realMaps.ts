import * as THREE from 'three';

const NASA_CDN = 'https://cdn.jsdelivr.net/npm/three-globe/example/img';

export const REAL_MAP_URLS = {
  night: `${NASA_CDN}/earth-night.jpg`,            // 4096×2048 NASA Black Marble
  topology: `${NASA_CDN}/earth-topology.png`,      // 2048×1024 ETOPO / SRTM elevation
  dark: `${NASA_CDN}/earth-dark.jpg`,              // 2048×1024 dark earth basemap
  water: `${NASA_CDN}/earth-water.png`,            // 1600×800 ocean/land mask
};

export interface RealEarthMaps {
  night: THREE.Texture | null;
  dark: THREE.Texture | null;
  normalMap: THREE.DataTexture | null;
  dataMap: THREE.DataTexture | null;
}

const state: RealEarthMaps = {
  night: null,
  dark: null,
  normalMap: null,
  dataMap: null,
};

let started = false;
const listeners = new Set<() => void>();

function notify(): void {
  listeners.forEach((cb) => cb());
}

function loadImage(url: string): Promise<HTMLImageElement> {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.decoding = 'async';
    img.onload = () => resolve(img);
    img.onerror = () => reject(new Error(`Failed to load ${url}`));
    img.src = url;
  });
}

function buildSRTMNormalAndDataMaps(
  topoImg: HTMLImageElement,
  waterImg: HTMLImageElement | null,
  maxAnisotropy: number
): { normalMap: THREE.DataTexture; dataMap: THREE.DataTexture } {
  const w = 1024;
  const h = 512;

  const tCanvas = document.createElement('canvas');
  tCanvas.width = w;
  tCanvas.height = h;
  const tCtx = tCanvas.getContext('2d', { willReadFrequently: true })!;
  tCtx.drawImage(topoImg, 0, 0, w, h);
  const tData = tCtx.getImageData(0, 0, w, h).data;

  let wData: Uint8ClampedArray | null = null;
  if (waterImg) {
    const wCanvas = document.createElement('canvas');
    wCanvas.width = w;
    wCanvas.height = h;
    const wCtx = wCanvas.getContext('2d', { willReadFrequently: true })!;
    wCtx.drawImage(waterImg, 0, 0, w, h);
    wData = wCtx.getImageData(0, 0, w, h).data;
  }

  const elev = new Float32Array(w * h);
  for (let i = 0; i < w * h; i++) {
    elev[i] = tData[i * 4] / 255;
  }

  const normBytes = new Uint8Array(w * h * 4);
  const dataBytes = new Uint8Array(w * h * 4);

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
      const o = idx * 4;

      const e = elev[idx];
      const isWater = wData ? wData[o] > 128 : e < 0.04;
      const isLand = !isWater;

      const hL = elev[row + xl];
      const hR = elev[row + xr];
      const hU = elev[yu + x];
      const hD = elev[yd + x];

      const strength = isLand ? 8.8 : 0.8;
      let nx = (-(hR - hL) * strength) / cosScale;
      let ny = (hD - hU) * strength;
      let nz = 1.0;
      const invLen = 1.0 / Math.sqrt(nx * nx + ny * ny + nz * nz);
      nx *= invLen;
      ny *= invLen;
      nz *= invLen;

      normBytes[o] = Math.round((nx * 0.5 + 0.5) * 255);
      normBytes[o + 1] = Math.round((ny * 0.5 + 0.5) * 255);
      normBytes[o + 2] = Math.round((nz * 0.5 + 0.5) * 255);
      normBytes[o + 3] = 255;

      // R = roughness, G = landMask, B = elevation
      const rough = isLand ? (e > 0.65 ? 0.64 : 0.88) : 0.28;
      dataBytes[o] = Math.round(rough * 255);
      dataBytes[o + 1] = isLand ? 255 : 0;
      dataBytes[o + 2] = Math.round(e * 255);
      dataBytes[o + 3] = 255;
    }
  }

  const normalMap = new THREE.DataTexture(normBytes, w, h, THREE.RGBAFormat);
  normalMap.colorSpace = THREE.NoColorSpace;
  normalMap.flipY = true;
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

  return { normalMap, dataMap };
}

function makeColorTexture(img: HTMLImageElement, maxAnisotropy: number): THREE.Texture {
  const tex = new THREE.Texture(img);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.wrapS = THREE.RepeatWrapping;
  tex.wrapT = THREE.ClampToEdgeWrapping;
  tex.magFilter = THREE.LinearFilter;
  tex.minFilter = THREE.LinearMipmapLinearFilter;
  tex.generateMipmaps = true;
  tex.anisotropy = Math.min(8, maxAnisotropy);
  tex.needsUpdate = true;
  return tex;
}

/**
 * Initiates background loading of high-resolution NASA Black Marble,
 * dark basemap, ocean mask, and real SRTM/ETOPO elevation normal map.
 */
export function startRealMapsLoad(maxAnisotropy: number): void {
  if (started) return;
  started = true;

  loadImage(REAL_MAP_URLS.night)
    .then((img) => {
      state.night = makeColorTexture(img, maxAnisotropy);
      notify();
    })
    .catch(() => {
      // Silently keep procedural fallback
    });

  loadImage(REAL_MAP_URLS.dark)
    .then((img) => {
      state.dark = makeColorTexture(img, maxAnisotropy);
      notify();
    })
    .catch(() => {
      // Silently keep fallback
    });

  Promise.all([
    loadImage(REAL_MAP_URLS.topology),
    loadImage(REAL_MAP_URLS.water).catch(() => null),
  ])
    .then(([topoImg, waterImg]) => {
      const maps = buildSRTMNormalAndDataMaps(topoImg, waterImg, maxAnisotropy);
      state.normalMap = maps.normalMap;
      state.dataMap = maps.dataMap;
      notify();
    })
    .catch(() => {
      // Silently keep procedural normal map
    });
}

export function getRealEarthMaps(): RealEarthMaps {
  return state;
}

export function subscribeRealEarthMaps(cb: () => void): () => void {
  listeners.add(cb);
  return () => listeners.delete(cb);
}
