import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(__dirname, '..');
const srcDir = resolve(webRoot, '..', 'focustrail_flutter', 'assets', 'data');
const outDir = resolve(webRoot, 'lib', 'data');

const files = [
  'routes.json',
  'trail_landmarks.json',
  'narrative_segments.json',
];

mkdirSync(outDir, { recursive: true });

let routes = null;
let landmarksDoc = null;
for (const f of files) {
  const p = resolve(srcDir, f);
  if (!existsSync(p)) {
    console.warn('[sync] skip missing', f);
    continue;
  }
  const raw = readFileSync(p, 'utf8');
  const json = JSON.parse(raw);
  if (f === 'routes.json') routes = json;
  if (f === 'trail_landmarks.json') landmarksDoc = json;
  writeFileSync(resolve(outDir, f), raw);
  console.log('[sync] copied', f);
}

if (!Array.isArray(routes) || routes.length === 0) {
  throw new Error('[sync] routes.json must be a non-empty array');
}

const ids = new Set();
for (const r of routes) {
  if (!r.id) throw new Error('[sync] route missing id');
  if (ids.has(r.id)) throw new Error(`[sync] duplicate route id ${r.id}`);
  ids.add(r.id);
  if (!Array.isArray(r.coordinates) || r.coordinates.length < 2) {
    throw new Error(`[sync] route ${r.id} coordinates invalid`);
  }
  for (const c of r.coordinates) {
    if (typeof c.lat !== 'number' || typeof c.lng !== 'number') {
      throw new Error(`[sync] route ${r.id} coordinate malformed`);
    }
  }
  const ms = r.milestones || [];
  if (ms.length && ms[0].km !== 0) {
    throw new Error(`[sync] route ${r.id} first milestone km must be 0`);
  }
  let prev = -1;
  for (const m of ms) {
    if (typeof m.km !== 'number' || m.km < prev) {
      throw new Error(`[sync] route ${r.id} milestones must be ascending`);
    }
    prev = m.km;
  }
  if (ms.length) {
    const last = ms[ms.length - 1];
    if (!last.isFinish || Math.abs(last.km - r.distanceKm) > 0.05) {
      throw new Error(`[sync] route ${r.id} finish milestone must match distanceKm`);
    }
  }
  if (!r.coverImage) throw new Error(`[sync] route ${r.id} missing coverImage`);
}

if (landmarksDoc) {
  const list = landmarksDoc.landmarks || [];
  for (const lm of list) {
    if (!ids.has(lm.routeId)) {
      throw new Error(`[sync] landmark ${lm.id} references unknown route ${lm.routeId}`);
    }
    if (typeof lm.lat !== 'number' || typeof lm.lng !== 'number') {
      throw new Error(`[sync] landmark ${lm.id} coordinate malformed`);
    }
  }
  const presets = landmarksDoc.regionPresets || [];
  for (const p of presets) {
    if (!p.id || !Array.isArray(p.bounds) || p.bounds.length !== 2) {
      throw new Error('[sync] region preset malformed');
    }
  }
  const shortLabels = landmarksDoc.routeShortPlaceLabels;
  if (shortLabels !== undefined) {
    if (!shortLabels || typeof shortLabels !== 'object' || Array.isArray(shortLabels)) {
      throw new Error('[sync] routeShortPlaceLabels must be an object');
    }
    for (const [routeId, label] of Object.entries(shortLabels)) {
      if (typeof label !== 'string' || label.trim() === '') {
        throw new Error(`[sync] routeShortPlaceLabels.${routeId} must be a non-empty string`);
      }
      if (!ids.has(routeId)) {
        console.warn(`[sync] routeShortPlaceLabels references unknown route ${routeId}`);
      }
    }
  }
}

console.log(`[sync] OK - ${routes.length} routes, ${(landmarksDoc?.landmarks || []).length} landmarks`);