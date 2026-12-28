// 漫游数据视觉抽检：图边 + OSM 建筑/水面 + 随机抽检路线叠加图，并校验抽检路线 ≥1 km 连续可达。
// 用法：node tools/roam_visual_check.mjs [--place <id>] [--cache <dir>] [--out <dir>] [--routes 10] [--min-route-m 1000] [--png]
import fs from 'node:fs/promises';
import fsSync from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { spawnSync } from 'node:child_process';
import { bboxContains, decodePolyline, haversineMeters } from './roam_geo.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, '..');
const ASSET_DIR = path.join(ROOT, 'focustrail_flutter', 'assets', 'data', 'roam');

const args = process.argv.slice(2);
const arg = (name, fallback) => {
  const index = args.indexOf(`--${name}`);
  return index >= 0 && args[index + 1] && !args[index + 1].startsWith('--') ? args[index + 1] : fallback;
};
const placeFilter = arg('place', null);
const cacheDir = path.resolve(arg('cache', path.join(__dirname, '.cache', 'roam')));
const outDir = path.resolve(arg('out', path.join(__dirname, '.cache', 'roam-visual')));
const routeCount = Number(arg('routes', '10'));
const minRouteM = Number(arg('min-route-m', '1000'));
const wantPng = args.includes('--png');

function mulberry32(seed) {
  let state = seed >>> 0;
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function parsePolygons(data) {
  const polygons = [];
  for (const element of data.elements ?? []) {
    if (element.type !== 'way' || !Array.isArray(element.geometry) || element.geometry.length < 3) continue;
    const polygon = element.geometry
      .filter((p) => Number.isFinite(p.lat) && Number.isFinite(p.lon))
      .map((p) => ({ lat: p.lat, lng: p.lon }));
    if (polygon.length >= 3) polygons.push(polygon);
  }
  return polygons;
}

async function loadOsmPolygons(placeId, kind) {
  let names = [];
  try {
    names = await fs.readdir(cacheDir);
  } catch {
    return [];
  }
  const prefix = `${placeId}-${kind}-`;
  const polygons = [];
  for (const name of names.filter((n) => n.startsWith(prefix) && n.endsWith('.json'))) {
    try {
      const data = JSON.parse(await fs.readFile(path.join(cacheDir, name), 'utf8'));
      polygons.push(...parsePolygons(data));
    } catch {
      // ignore unreadable cache file
    }
  }
  return polygons;
}

function buildGraphModel(graph) {
  const edges = graph.edges.map((edge) => ({
    ...edge,
    geometry: decodePolyline(edge.geom, 1e6),
  }));
  const adjacency = new Map();
  edges.forEach((edge, index) => {
    if (!adjacency.has(edge.from)) adjacency.set(edge.from, []);
    if (!adjacency.has(edge.to)) adjacency.set(edge.to, []);
    adjacency.get(edge.from).push(index);
    adjacency.get(edge.to).push(index);
  });
  return { edges, adjacency };
}

function generateRoute(graph, model, startNode, seed, targetM) {
  const rng = mulberry32(seed);
  let current = startNode;
  let previousEdge = -1;
  const visited = new Set();
  const edgeIds = [];
  const nodeIds = [current];
  const coordinates = [];
  let distanceM = 0;
  let guard = 0;
  while (distanceM < targetM && guard < 20000) {
    guard += 1;
    const candidates = model.adjacency.get(current) ?? [];
    if (candidates.length === 0) break;
    const forward = candidates.filter((index) => index !== previousEdge);
    const pool = forward.length > 0 ? forward : candidates;
    const unvisited = pool.filter((index) => !visited.has(index));
    const choices = unvisited.length > 0 ? unvisited : pool;
    const edgeIndex = choices[Math.floor(rng() * choices.length)];
    const edge = model.edges[edgeIndex];
    const forwardEdge = edge.from === current;
    const next = forwardEdge ? edge.to : edge.from;
    const geometry = forwardEdge ? edge.geometry : [...edge.geometry].reverse();
    if (coordinates.length === 0) coordinates.push(geometry[0]);
    for (let i = 1; i < geometry.length; i += 1) coordinates.push(geometry[i]);
    distanceM += edge.len;
    edgeIds.push(edge.id);
    nodeIds.push(next);
    visited.add(edgeIndex);
    previousEdge = edgeIndex;
    current = next;
  }
  return { edgeIds, nodeIds, coordinates, distanceM };
}

function validateRoute(place, graph, model, route) {
  const errors = [];
  if (route.distanceM < minRouteM) errors.push(`length ${route.distanceM.toFixed(1)}m < ${minRouteM}m`);
  if (route.coordinates.length < 2) errors.push('coordinates < 2');
  if (route.nodeIds.length !== route.edgeIds.length + 1) errors.push('node/edge count mismatch');
  for (let i = 0; i < route.edgeIds.length; i += 1) {
    const edge = model.edges.find((item) => item.id === route.edgeIds[i]);
    if (!edge) {
      errors.push(`unknown edge ${route.edgeIds[i]}`);
      continue;
    }
    const from = route.nodeIds[i];
    const to = route.nodeIds[i + 1];
    if (!((edge.from === from && edge.to === to) || (edge.from === to && edge.to === from))) {
      errors.push(`edge ${edge.id} not continuous at step ${i}`);
    }
  }
  for (const point of route.coordinates) {
    if (!bboxContains(place.bbox, point.lat, point.lng)) {
      errors.push('coordinate outside bbox');
      break;
    }
  }
  return errors;
}

function makeProjector(bbox, size = 1000, pad = 36) {
  const midLat = (bbox.south + bbox.north) / 2;
  const kx = Math.cos((midLat * Math.PI) / 180);
  const width = (bbox.east - bbox.west) * kx;
  const height = bbox.north - bbox.south;
  const scale = Math.min((size - pad * 2) / width, (size - pad * 2) / height);
  const offsetX = (size - width * scale) / 2;
  const offsetY = (size - height * scale) / 2;
  return (lat, lng) => [
    offsetX + (lng - bbox.west) * kx * scale,
    offsetY + (bbox.north - lat) * scale,
  ];
}

function polygonPath(polygon, project) {
  return polygon
    .map((point, index) => {
      const [x, y] = project(point.lat, point.lng);
      return `${index === 0 ? 'M' : 'L'}${x.toFixed(1)},${y.toFixed(1)}`;
    })
    .join(' ') + ' Z';
}

function polylinePath(points, project) {
  return points
    .map((point, index) => {
      const [x, y] = project(point.lat, point.lng);
      return `${index === 0 ? 'M' : 'L'}${x.toFixed(1)},${y.toFixed(1)}`;
    })
    .join(' ');
}

function buildSvg(place, graph, model, buildings, water, routes) {
  const size = 1000;
  const project = makeProjector(place.bbox, size);
  const parts = [];
  parts.push(`<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 ${size} ${size}">`);
  parts.push(`<rect width="${size}" height="${size}" fill="#f7f4ee"/>`);
  parts.push(`<text x="16" y="24" font-family="sans-serif" font-size="18" fill="#1f2937">${place.id} · ${place.name} / ${place.englishName}</text>`);
  parts.push(`<text x="16" y="44" font-family="sans-serif" font-size="11" fill="#6b7280">blue: graph edges · gray: buildings · light blue: water · red: sampled routes · green: anchors</text>`);
  for (const polygon of buildings) {
    parts.push(`<path d="${polygonPath(polygon, project)}" fill="#d1d5db" fill-opacity="0.55" stroke="#9ca3af" stroke-width="0.4"/>`);
  }
  for (const polygon of water) {
    parts.push(`<path d="${polygonPath(polygon, project)}" fill="#93c5fd" fill-opacity="0.55" stroke="#60a5fa" stroke-width="0.5"/>`);
  }
  for (const edge of model.edges) {
    parts.push(`<path d="${polylinePath(edge.geometry, project)}" fill="none" stroke="#2563eb" stroke-width="1" stroke-opacity="0.55"/>`);
  }
  for (const route of routes) {
    parts.push(`<path d="${polylinePath(route.coordinates, project)}" fill="none" stroke="#dc2626" stroke-width="2" stroke-opacity="0.7"/>`);
  }
  for (const anchor of place.startAnchors) {
    const [x, y] = project(anchor.lat, anchor.lng);
    parts.push(`<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="5" fill="#16a34a" stroke="#ffffff" stroke-width="1.5"/>`);
    parts.push(`<text x="${(x + 8).toFixed(1)}" y="${(y + 4).toFixed(1)}" font-family="sans-serif" font-size="11" fill="#166534">${anchor.name}</text>`);
  }
  parts.push(`<text x="16" y="${size - 16}" font-family="sans-serif" font-size="11" fill="#6b7280">${graph.nodes.length} nodes · ${graph.edges.length} edges · ${graph.pois.length} POIs · ${routes.length} routes ≥ ${minRouteM}m</text>`);
  parts.push('</svg>');
  return parts.join('\n');
}

function findBrowser() {
  const candidates = [
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    'C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe',
    '/usr/bin/google-chrome',
    '/usr/bin/chromium',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  ];
  return candidates.find((candidate) => fsSync.existsSync(candidate)) ?? null;
}

async function renderPng(htmlPath, pngPath) {
  const browser = findBrowser();
  if (!browser) return false;
  const profile = path.join(outDir, '.chrome-profile');
  const result = spawnSync(
    browser,
    [
      '--headless=new',
      '--disable-gpu',
      '--hide-scrollbars',
      '--window-size=1000,1000',
      '--virtual-time-budget=3000',
      `--user-data-dir=${profile}`,
      `--screenshot=${pngPath}`,
      pathToFileURL(htmlPath).href,
    ],
    { stdio: 'ignore', timeout: 60000 },
  );
  return result.status === 0 && fsSync.existsSync(pngPath);
}

async function main() {
  const places = JSON.parse(await fs.readFile(path.join(ASSET_DIR, 'places.json'), 'utf8'));
  const targets = places.filter((place) => !placeFilter || place.id === placeFilter);
  if (targets.length === 0) throw new Error(`Unknown place: ${placeFilter}`);
  await fs.mkdir(outDir, { recursive: true });
  let failed = false;
  const indexLines = ['<!doctype html><meta charset="utf-8"><title>roam visual check</title><body style="font-family:sans-serif">'];
  for (const place of targets) {
    const graphPath = path.join(ROOT, 'focustrail_flutter', place.graphAsset);
    const graph = JSON.parse(await fs.readFile(graphPath, 'utf8'));
    const model = buildGraphModel(graph);
    const buildings = await loadOsmPolygons(place.id, 'buildings');
    const water = await loadOsmPolygons(place.id, 'water');
    const anchorNodes = place.startAnchors.map((anchor) => anchor.nodeId);
    const routes = [];
    for (let i = 0; i < routeCount; i += 1) {
      const startNode = anchorNodes[i % anchorNodes.length];
      const route = generateRoute(graph, model, startNode, 1000 + i * 97 + place.id.length, minRouteM);
      const errors = validateRoute(place, graph, model, route);
      if (errors.length > 0) {
        failed = true;
        console.error(`[roam-visual] ${place.id} route ${i + 1}: ${errors.join('; ')}`);
      }
      routes.push(route);
    }
    const svg = buildSvg(place, graph, model, buildings, water, routes);
    const svgPath = path.join(outDir, `${place.id}.svg`);
    const htmlPath = path.join(outDir, `${place.id}.html`);
    await fs.writeFile(svgPath, svg);
    await fs.writeFile(htmlPath, `<!doctype html><meta charset="utf-8"><title>${place.id}</title><body style="margin:0">${svg}</body>`);
    let pngNote = '';
    if (wantPng) {
      const pngPath = path.join(outDir, `${place.id}.png`);
      const ok = await renderPng(htmlPath, pngPath);
      pngNote = ok ? ` · png ${path.relative(ROOT, pngPath)}` : ' · png failed';
    }
    indexLines.push(`<p><a href="${place.id}.html">${place.id}</a> · ${routes.length} routes · ${graph.nodes.length} nodes · ${graph.edges.length} edges · ${graph.pois.length} POIs${pngNote}</p>`);
    console.log(
      `[roam-visual] ${place.id}: ${graph.nodes.length} nodes, ${graph.edges.length} edges, ${graph.pois.length} pois, ` +
      `buildings ${buildings.length}, water ${water.length}, routes ${routes.length} (min ${Math.min(...routes.map((r) => r.distanceM)).toFixed(0)}m)${pngNote}`,
    );
  }
  indexLines.push('</body>');
  await fs.writeFile(path.join(outDir, 'index.html'), indexLines.join('\n'));
  if (failed) {
    console.error('[roam-visual] FAILED: some sampled routes did not pass continuity/length checks');
    process.exit(1);
  }
  console.log(`[roam-visual] OK (${targets.length} places, ${routeCount} routes each ≥ ${minRouteM}m, output ${path.relative(ROOT, outDir)})`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
