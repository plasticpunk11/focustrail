import { mkdirSync, existsSync, readFileSync, writeFileSync, statSync } from 'node:fs';
import { dirname, resolve, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const __dirname = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(__dirname, '..');
const repoRoot = resolve(webRoot, '..');
const flutterAssets = resolve(repoRoot, 'focustrail_flutter', 'assets');
const imgOut = resolve(webRoot, 'public', 'img');
const routeOut = resolve(webRoot, 'public', 'img', 'routes');
const dataOut = resolve(webRoot, 'public', 'data');

mkdirSync(routeOut, { recursive: true });
mkdirSync(dataOut, { recursive: true });

const routes = JSON.parse(readFileSync(resolve(webRoot, 'lib', 'data', 'routes.json'), 'utf8'));
const landmarksDoc = JSON.parse(
  readFileSync(resolve(webRoot, 'lib', 'data', 'trail_landmarks.json'), 'utf8'),
);

const SIZES = [480, 960];
const fresh = (file) => existsSync(file) && statSync(file).size > 1024;

let generated = 0;
let skipped = 0;

for (const route of routes) {
  const src = resolve(repoRoot, 'focustrail_flutter', route.coverImage);
  const targets = SIZES.map((w) => join(routeOut, `${route.id}-${w}.webp`));
  if (targets.every(fresh)) {
    skipped += 1;
  } else if (!existsSync(src)) {
    console.warn('[img] missing source', route.id, route.coverImage);
  } else {
    for (let i = 0; i < SIZES.length; i += 1) {
      if (fresh(targets[i])) continue;
      await sharp(src)
        .rotate()
        .resize({ width: SIZES[i], withoutEnlargement: true })
        .webp({ quality: 78, effort: 4 })
        .toFile(targets[i]);
    }
    generated += 1;
  }
}

const heroCandidates = [
  resolve(webRoot, '.shots', 'p1', 'hero-map.png'),
  resolve(webRoot, '.shots', 'live-experience.png'),
  resolve(webRoot, '.shots', 'final-experience.png'),
  resolve(webRoot, '.shots', 'exp-debug.png'),
];
const heroSrc = heroCandidates.find((p) => existsSync(p));
if (heroSrc) {
  await sharp(heroSrc).resize({ width: 1440 }).webp({ quality: 80 }).toFile(
    resolve(imgOut, 'hero-3d.webp'),
  );
  console.log('[img] hero from', heroSrc);
}

const mapRoutes = routes.map((r) => ({
  id: r.id,
  name: r.name,
  englishName: r.englishName,
  region: r.region,
  country: r.country,
  themes: r.themes,
  difficulty: r.difficulty,
  distanceKm: r.distanceKm,
  coords: r.coordinates.map((c) => [c.lng, c.lat]),
}));

const mapLandmarks = (landmarksDoc.landmarks || []).map((l) => ({
  id: l.id,
  routeId: l.routeId,
  name: l.name,
  subtitle: l.subtitle,
  kind: l.kind,
  lat: l.lat,
  lng: l.lng,
  eleM: l.eleM,
}));

writeFileSync(resolve(dataOut, 'routes-map.json'), JSON.stringify(mapRoutes));
writeFileSync(
  resolve(dataOut, 'map-meta.json'),
  JSON.stringify({
    routeCount: mapRoutes.length,
    presets: landmarksDoc.regionPresets || [],
    shortLabels: landmarksDoc.routeShortPlaceLabels || {},
    landmarks: mapLandmarks,
  }),
);

const TILEJSON_FALLBACK =
  'https://tiles.openfreemap.org/planet/20261122_124456_pt/{z}/{x}/{y}.pbf';
const tilejsonPath = resolve(dataOut, 'planet-tilejson.json');
const libTilesPath = resolve(webRoot, 'lib', 'data', 'planet-tiles.json');
try {
  const res = await fetch('https://tiles.openfreemap.org/planet', {
    headers: { 'user-agent': 'focustrail-build' },
  });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const doc = await res.json();
  if (!Array.isArray(doc.tiles) || doc.tiles.length === 0) {
    throw new Error('tilejson missing tiles');
  }
  const minimal = {
    tiles: doc.tiles,
    minzoom: doc.minzoom ?? 0,
    maxzoom: doc.maxzoom ?? 14,
  };
  writeFileSync(tilejsonPath, JSON.stringify(minimal));
  writeFileSync(libTilesPath, JSON.stringify(minimal));
  console.log('[data] planet tilejson', doc.tiles[0]);
} catch (error) {
  if (!existsSync(tilejsonPath)) {
    const minimal = {
      tiles: [TILEJSON_FALLBACK],
      minzoom: 0,
      maxzoom: 14,
    };
    writeFileSync(tilejsonPath, JSON.stringify(minimal));
    writeFileSync(libTilesPath, JSON.stringify(minimal));
    console.warn('[data] tilejson fetch failed, wrote fallback');
  } else {
    console.warn('[data] tilejson fetch failed, keeping existing');
  }
  console.warn('[data]', String(error?.message || error));
}

console.log(`[img] covers generated ${generated}, cached ${skipped}`);
console.log(`[data] routes-map.json ${mapRoutes.length} routes`);