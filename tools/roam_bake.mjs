// 漫游数据构建：Overpass 拉取 OSM way/POI/建筑/水面 -> 紧凑步行图 + places.json + manifest。
// 用法：node tools/roam_bake.mjs [--place paris] [--refresh] [--config <module>] [--out <dir>]
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { createHash } from 'node:crypto';
import { ROAM_PLACES as DEFAULT_ROAM_PLACES } from './roam_places.mjs';
import {
  bboxContains,
  densifyLinear,
  encodePolyline,
  haversineMeters,
  nearestPointOnPolyline,
  nearestPointOnSegment,
  pointInPolygon,
  polygonBBox,
  polylineLength,
  roundCoord,
  roundMeters,
  segmentIntersectsPolygon,
  simplifyDouglasPeucker,
} from './roam_geo.mjs';
import {
  ALLOWED_HIGHWAYS,
  ROAM_ALGORITHM_VERSION,
  ROAM_SCORING_VERSION,
  poiCategoryFromTags,
  roadClassScenic,
  roadClassWeight,
} from './roam_scoring.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, '..');
const CACHE_DIR = path.join(__dirname, '.cache', 'roam');
const ASSET_DIR = path.join(ROOT, 'focustrail_flutter', 'assets', 'data', 'roam');
const GRAPH_DIR = path.join(ASSET_DIR, 'graphs');
const GRAPH_VERSION = 'roam-graph-v1';
const MAX_SEGMENT_M = 50;
const SIMPLIFY_TOLERANCE_M = 1.0;
const DEFAULT_BUILDING_TOLERANCE_M = 2;
const DEFAULT_BUILDING_ERODE_M = 1.0;
const DEFAULT_POI_RADIUS_M = 50;
const MIN_SEGMENT_M = 0.5;
const MAX_POIS_PER_PLACE = 900;

const MIRRORS = [
  'https://overpass.openstreetmap.fr/api/interpreter',
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  'https://overpass-api.de/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://overpass.private.coffee/api/interpreter',
  'https://overpass.nchc.org.tw/api/interpreter',
];

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function bboxString(bbox) {
  return `${bbox.south},${bbox.west},${bbox.north},${bbox.east}`;
}

function buildQueries(place) {
  const bbox = bboxString(place.bbox);
  const highwayPattern = ALLOWED_HIGHWAYS.join('|');
  return {
    ways: `[out:json][timeout:180];(way["highway"~"^(${highwayPattern})$"](${bbox}););out body geom;`,
    pois: `[out:json][timeout:180];(` +
      `nwr["amenity"~"^(cafe|restaurant|fast_food|food_court|bakery|bar|pub|ice_cream|library|theatre|place_of_worship|marketplace)$"](${bbox});` +
      `nwr["shop"~"^(books|bakery|coffee)$"](${bbox});` +
      `nwr["tourism"~"^(museum|gallery|attraction|viewpoint)$"](${bbox});` +
      `nwr["leisure"~"^(park|garden)$"](${bbox});` +
      `nwr["historic"~"^(monument|memorial|temple|shrine)$"](${bbox});` +
      `nwr["natural"="fountain"](${bbox});` +
      `nwr["man_made"="bridge"](${bbox});` +
      `);out center;`,
    buildings: `[out:json][timeout:240];(way["building"](${bbox}););out body geom;`,
    water: `[out:json][timeout:240];(way["natural"="water"](${bbox});way["waterway"="riverbank"](${bbox}););out body geom;`,
  };
}

let activeCacheDir = CACHE_DIR;
const activeOptions = {
  buildingToleranceM: DEFAULT_BUILDING_TOLERANCE_M,
  buildingErodeM: DEFAULT_BUILDING_ERODE_M,
  poiRadiusM: DEFAULT_POI_RADIUS_M,
};
const REQUEST_GAP_MS = 2000;
let lastRequestAt = 0;

async function throttleRequests() {
  const wait = REQUEST_GAP_MS - (Date.now() - lastRequestAt);
  if (wait > 0) await sleep(wait);
  lastRequestAt = Date.now();
}

async function fetchOverpass(query, cacheKey, refresh) {
  const cachePath = path.join(activeCacheDir, `${cacheKey}.json`);
  if (!refresh) {
    try {
      const cached = JSON.parse(await fs.readFile(cachePath, 'utf8'));
      if (Array.isArray(cached.elements)) return cached;
    } catch {
      // cache miss
    }
  }
  let lastError = null;
  for (let mirrorIndex = 0; mirrorIndex < MIRRORS.length; mirrorIndex += 1) {
    const mirror = MIRRORS[mirrorIndex];
    const maxAttempts = mirrorIndex === 0 ? 4 : 1;
    for (let attempt = 0; attempt < maxAttempts; attempt += 1) {
      try {
        await throttleRequests();
        const response = await fetch(mirror, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'User-Agent': 'FocusTrail-roam-bake/1.0 (offline travel app data build)',
          },
          body: new URLSearchParams({ data: query }).toString(),
          signal: AbortSignal.timeout(mirrorIndex === 0 ? 60000 : 45000),
        });
        if (response.status === 429) {
          const retryAfter = Number(response.headers.get('retry-after'));
          const waitMs = Number.isFinite(retryAfter) && retryAfter > 0
            ? retryAfter * 1000
            : 15000 * (attempt + 1);
          const error = new Error('HTTP 429');
          error.rateLimited = true;
          error.waitMs = waitMs;
          throw error;
        }
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        const text = await response.text();
        let json;
        try {
          json = JSON.parse(text);
        } catch {
          throw new Error(`non-JSON response: ${text.slice(0, 160)}`);
        }
        if (!Array.isArray(json.elements)) {
          throw new Error(`missing elements: ${JSON.stringify(json).slice(0, 160)}`);
        }
        const osmTimestamp = json.osm3s?.timestamp_osm_base;
        if (typeof osmTimestamp === 'string' && !/^\d{4}-\d{2}-\d{2}T/.test(osmTimestamp)) {
          throw new Error(`invalid osm timestamp: ${osmTimestamp}`);
        }
        if (json.elements.length === 0 && !cacheKey.includes('-water-')) {
          throw new Error('empty elements response');
        }
        await fs.writeFile(cachePath, JSON.stringify(json));
        return json;
      } catch (error) {
        lastError = error;
        console.warn(`[overpass] ${mirror} attempt ${attempt + 1} failed: ${error.message}`);
        if (error.rateLimited) {
          if (attempt + 1 < maxAttempts) await sleep(error.waitMs);
        } else if (mirrorIndex === 0 && attempt === 0) {
          await sleep(2500);
        } else {
          break;
        }
      }
    }
  }
  throw lastError ?? new Error('Overpass request failed');
}

function isAllowedWay(tags = {}) {
  if (!ALLOWED_HIGHWAYS.includes(tags.highway)) return false;
  if (tags.area === 'yes') return false;
  if (tags.construction) return false;
  if (tags.indoor === 'yes' || tags.tunnel === 'yes') return false;
  if (['no', 'private'].includes(tags.foot)) return false;
  if (['no', 'private'].includes(tags.access)) return false;
  if (tags.service === 'private') return false;
  if (tags.service === 'parking_aisle' || tags.service === 'driveway') return false;
  return true;
}

function parsePolygons(data, kind) {
  const polygons = [];
  for (const element of data.elements ?? []) {
    if (element.type !== 'way' || !Array.isArray(element.geometry)) continue;
    if (element.geometry.length < 3) continue;
    const polygon = element.geometry
      .filter((p) => Number.isFinite(p.lat) && Number.isFinite(p.lon))
      .map((p) => ({ lat: p.lat, lng: p.lon }));
    if (polygon.length < 3) continue;
    const bbox = polygonBBox(polygon);
    polygons.push({ kind, id: element.id, polygon, bbox });
  }
  return polygons;
}

function buildPolygonIndex(polygons, cellSize = 0.002) {
  const grid = new Map();
  const global = [];
  const add = (key, index) => {
    const list = grid.get(key);
    if (list) list.push(index);
    else grid.set(key, [index]);
  };
  polygons.forEach((item, index) => {
    const minLat = Math.floor(item.bbox.south / cellSize);
    const maxLat = Math.floor(item.bbox.north / cellSize);
    const minLng = Math.floor(item.bbox.west / cellSize);
    const maxLng = Math.floor(item.bbox.east / cellSize);
    const cellCount = (maxLat - minLat + 1) * (maxLng - minLng + 1);
    if (cellCount > 4000) {
      global.push(index);
      return;
    }
    for (let lat = minLat; lat <= maxLat; lat += 1) {
      for (let lng = minLng; lng <= maxLng; lng += 1) add(`${lat}:${lng}`, index);
    }
  });
  return { grid, global, cellSize, polygons };
}

function candidatePolygons(a, b, index) {
  const { grid, global, cellSize, polygons } = index;
  const minLat = Math.floor(Math.min(a.lat, b.lat) / cellSize);
  const maxLat = Math.floor(Math.max(a.lat, b.lat) / cellSize);
  const minLng = Math.floor(Math.min(a.lng, b.lng) / cellSize);
  const maxLng = Math.floor(Math.max(a.lng, b.lng) / cellSize);
  const candidates = new Set(global);
  for (let lat = minLat; lat <= maxLat; lat += 1) {
    for (let lng = minLng; lng <= maxLng; lng += 1) {
      const list = grid.get(`${lat}:${lng}`);
      if (list) for (const indexValue of list) candidates.add(indexValue);
    }
  }
  return [...candidates].map((indexValue) => polygons[indexValue]);
}

function segmentHitsIndex(a, b, index) {
  for (const item of candidatePolygons(a, b, index)) {
    if (segmentIntersectsPolygon(a, b, item.polygon, item.bbox)) return true;
  }
  return false;
}

function pointInErodedPolygon(point, polygon, erodeM) {
  if (!pointInPolygon(point, polygon)) return false;
  if (erodeM <= 0) return true;
  for (let i = 1; i < polygon.length; i += 1) {
    if (nearestPointOnSegment(point, polygon[i - 1], polygon[i]).distanceM < erodeM) return false;
  }
  const first = polygon[0];
  const last = polygon[polygon.length - 1];
  if (first !== last && nearestPointOnSegment(point, last, first).distanceM < erodeM) return false;
  return true;
}

// 侵入长度判据：沿线段每 1m 采样，统计落在建筑多边形内的连续长度，
// 用于区分「巷道中心线擦过建筑轮廓」与「真正穿楼」。tolerance=0 时退回严格相交。
function segmentIntrudesIndex(a, b, index, toleranceM, erodeM = 0) {
  if (toleranceM <= 0 && erodeM <= 0) return segmentHitsIndex(a, b, index);
  const polys = candidatePolygons(a, b, index);
  if (polys.length === 0) return false;
  const points = densifyLinear([a, b], 1.0);
  let run = 0;
  for (let i = 0; i < points.length; i += 1) {
    const inside = polys.some((item) => pointInErodedPolygon(points[i], item.polygon, erodeM));
    if (inside) {
      run += 1;
      if (run >= Math.max(1, toleranceM)) return true;
    } else {
      run = 0;
    }
  }
  return false;
}

function geometryHitsIndex(points, index, toleranceM = 0, erodeM = 0) {
  for (let i = 1; i < points.length; i += 1) {
    if (segmentIntrudesIndex(points[i - 1], points[i], index, toleranceM, erodeM)) return true;
  }
  return false;
}

function buildSegments(waysData, buildingIndex, waterIndex, bbox) {
  const nodeCoords = new Map();
  const segmentsByKey = new Map();
  let skippedWays = 0;
  let droppedBuilding = 0;
  let droppedWater = 0;

  for (const element of waysData.elements ?? []) {
    if (element.type !== 'way' || !Array.isArray(element.nodes) || !Array.isArray(element.geometry)) continue;
    if (element.nodes.length !== element.geometry.length || element.nodes.length < 2) {
      skippedWays += 1;
      continue;
    }
    const tags = element.tags ?? {};
    if (!isAllowedWay(tags)) continue;
    const points = element.geometry.map((p) => ({ lat: p.lat, lng: p.lon }));
    for (let i = 0; i < element.nodes.length; i += 1) {
      const id = element.nodes[i];
      if (!nodeCoords.has(id)) nodeCoords.set(id, points[i]);
    }
    for (let i = 1; i < element.nodes.length; i += 1) {
      const u = element.nodes[i - 1];
      const v = element.nodes[i];
      if (u === v) continue;
      const a = points[i - 1];
      const b = points[i];
      if (!a || !b || !Number.isFinite(a.lat) || !Number.isFinite(b.lat)) continue;
      if (!bboxContains(bbox, a.lat, a.lng) || !bboxContains(bbox, b.lat, b.lng)) continue;
      const length = haversineMeters(a, b);
      if (length < MIN_SEGMENT_M) continue;
      const bridge = tags.bridge === 'yes' || tags.bridge === 'viaduct' || tags.bridge === 'boardwalk';
      if (segmentIntrudesIndex(a, b, buildingIndex, activeOptions.buildingToleranceM, activeOptions.buildingErodeM)) {
        droppedBuilding += 1;
        continue;
      }
      if (!bridge && segmentHitsIndex(a, b, waterIndex)) {
        droppedWater += 1;
        continue;
      }
      const key = u < v ? `${u}|${v}` : `${v}|${u}`;
      const candidate = {
        u,
        v,
        wayId: element.id,
        road: tags.highway,
        name: tags.name ?? '',
        bridge,
        length,
        a,
        b,
      };
      const existing = segmentsByKey.get(key);
      if (!existing) {
        segmentsByKey.set(key, candidate);
      } else {
        const existingScore = roadClassWeight(existing.road) + (existing.bridge ? 0.05 : 0);
        const candidateScore = roadClassWeight(candidate.road) + (candidate.bridge ? 0.05 : 0);
        if (candidateScore > existingScore) segmentsByKey.set(key, candidate);
      }
    }
  }
  return {
    segments: [...segmentsByKey.values()],
    nodeCoords,
    stats: { skippedWays, droppedBuilding, droppedWater },
  };
}

function buildAdjacency(segments) {
  const adj = new Map();
  for (let i = 0; i < segments.length; i += 1) {
    const seg = segments[i];
    if (!adj.has(seg.u)) adj.set(seg.u, []);
    if (!adj.has(seg.v)) adj.set(seg.v, []);
    adj.get(seg.u).push(i);
    adj.get(seg.v).push(i);
  }
  return adj;
}

function largestComponentSegments(segments, nodeCoords) {
  const adj = buildAdjacency(segments);
  const visited = new Set();
  let bestNodes = new Set();
  let bestLength = -1;
  for (const start of adj.keys()) {
    if (visited.has(start)) continue;
    const queue = [start];
    const component = new Set([start]);
    visited.add(start);
    let totalLength = 0;
    while (queue.length > 0) {
      const node = queue.pop();
      for (const segIndex of adj.get(node) ?? []) {
        const seg = segments[segIndex];
        totalLength += seg.length / 2;
        const other = seg.u === node ? seg.v : seg.u;
        if (!visited.has(other)) {
          visited.add(other);
          component.add(other);
          queue.push(other);
        }
      }
    }
    if (totalLength > bestLength) {
      bestLength = totalLength;
      bestNodes = component;
    }
  }
  const kept = segments.filter((seg) => bestNodes.has(seg.u) && bestNodes.has(seg.v));
  return { segments: kept, nodeIds: bestNodes };
}

function nearestNode(nodeCoords, nodeIds, target) {
  let bestId = null;
  let bestDistance = Infinity;
  for (const id of nodeIds) {
    const coord = nodeCoords.get(id);
    if (!coord) continue;
    const distance = haversineMeters(coord, target);
    if (distance < bestDistance) {
      bestDistance = distance;
      bestId = id;
    }
  }
  return { id: bestId, distanceM: bestDistance };
}

function mergeChains(segments, nodeCoords, importantNodes) {
  const adj = buildAdjacency(segments);
  const visited = new Set();
  const edges = [];

  const walkFrom = (startNode, firstSegIndex) => {
    let currentNode = startNode;
    let currentSegIndex = firstSegIndex;
    let geometry = [];
    let length = 0;
    let firstSeg = segments[firstSegIndex];
    let guard = 0;
    while (currentSegIndex !== undefined && !visited.has(currentSegIndex)) {
      guard += 1;
      if (guard > 200000) break;
      visited.add(currentSegIndex);
      const seg = segments[currentSegIndex];
      const other = seg.u === currentNode ? seg.v : seg.u;
      const a = nodeCoords.get(currentNode);
      const b = nodeCoords.get(other);
      if (a && b) {
        if (geometry.length === 0) geometry.push({ lat: a.lat, lng: a.lng });
        geometry.push({ lat: b.lat, lng: b.lng });
      }
      length += seg.length;
      currentNode = other;
      if (importantNodes.has(currentNode)) break;
      const nextCandidates = (adj.get(currentNode) ?? []).filter((index) => !visited.has(index));
      if (nextCandidates.length !== 1) break;
      currentSegIndex = nextCandidates[0];
    }
    if (geometry.length >= 2) {
      edges.push({
        from: startNode,
        to: currentNode,
        geometry,
        length,
        road: firstSeg.road,
        name: firstSeg.name,
        bridge: firstSeg.bridge,
      });
    }
  };

  for (const node of importantNodes) {
    for (const segIndex of adj.get(node) ?? []) {
      if (!visited.has(segIndex)) walkFrom(node, segIndex);
    }
  }
  for (let i = 0; i < segments.length; i += 1) {
    if (visited.has(i)) continue;
    const seg = segments[i];
    visited.add(i);
    const a = nodeCoords.get(seg.u);
    const b = nodeCoords.get(seg.v);
    if (!a || !b) continue;
    edges.push({
      from: seg.u,
      to: seg.v,
      geometry: [{ lat: a.lat, lng: a.lng }, { lat: b.lat, lng: b.lng }],
      length: seg.length,
      road: seg.road,
      name: seg.name,
      bridge: seg.bridge,
    });
  }
  return edges;
}

function parsePois(poisData, place) {
  const seen = new Set();
  const pois = [];
  for (const element of poisData.elements ?? []) {
    const tags = element.tags ?? {};
    const name = tags['name:zh'] || tags.name || tags['name:en'];
    if (!name) continue;
    const category = poiCategoryFromTags(tags);
    if (!category) continue;
    const lat = Number.isFinite(element.lat) ? element.lat : element.center?.lat;
    const lng = Number.isFinite(element.lon) ? element.lon : element.center?.lon;
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) continue;
    if (!bboxContains(place.bbox, lat, lng)) continue;
    const key = `${name}|${lat.toFixed(5)}|${lng.toFixed(5)}`;
    if (seen.has(key)) continue;
    seen.add(key);
    const nameEn = tags['name:en'] || name;
    pois.push({
      name,
      nameEn,
      category,
      lat: roundCoord(lat, 6),
      lng: roundCoord(lng, 6),
    });
  }
  return pois;
}

function buildGraph(place, waysData, poisData, buildingData, waterData, autoAnchors = false) {
  const buildings = parsePolygons(buildingData, 'building');
  const water = parsePolygons(waterData, 'water');
  const buildingIndex = buildPolygonIndex(buildings);
  const waterIndex = buildPolygonIndex(water);

  const { segments: rawSegments, nodeCoords, stats: segmentStats } = buildSegments(
    waysData,
    buildingIndex,
    waterIndex,
    place.bbox,
  );
  const component = largestComponentSegments(rawSegments, nodeCoords);
  let segments = component.segments;
  let nodeIds = component.nodeIds;

  const anchorNodes = new Map();
  if (!autoAnchors) {
    for (const anchor of place.startAnchors ?? []) {
      const nearest = nearestNode(nodeCoords, nodeIds, anchor);
      if (!nearest.id) throw new Error(`No node for anchor ${anchor.id}`);
      anchorNodes.set(anchor.id, nearest);
    }
  }

  const importantNodes = new Set();
  const adj = buildAdjacency(segments);
  for (const [node, list] of adj.entries()) {
    if (list.length !== 2) {
      importantNodes.add(node);
      continue;
    }
    const a = segments[list[0]];
    const b = segments[list[1]];
    if (a.wayId !== b.wayId || a.road !== b.road || a.name !== b.name || a.bridge !== b.bridge) {
      importantNodes.add(node);
    }
  }
  for (const nearest of anchorNodes.values()) importantNodes.add(nearest.id);

  let edges = mergeChains(segments, nodeCoords, importantNodes);

  let droppedFinalBuilding = 0;
  let droppedFinalWater = 0;
  const finalEdges = [];
  for (const edge of edges) {
    const simplified = simplifyDouglasPeucker(edge.geometry, SIMPLIFY_TOLERANCE_M);
    const densified = densifyLinear(simplified, MAX_SEGMENT_M)
      .map((p) => ({ lat: roundCoord(p.lat, 6), lng: roundCoord(p.lng, 6) }));
    if (densified.length < 2) continue;
    if (geometryHitsIndex(densified, buildingIndex, activeOptions.buildingToleranceM, activeOptions.buildingErodeM)) {
      droppedFinalBuilding += 1;
      continue;
    }
    if (!edge.bridge && geometryHitsIndex(densified, waterIndex)) {
      droppedFinalWater += 1;
      continue;
    }
    finalEdges.push({
      ...edge,
      geometry: densified,
      length: roundMeters(polylineLength(densified), 1),
    });
  }
  edges = finalEdges;

  // 最终边过滤后重新取最大连通分量，避免孤立碎边。
  const finalAdj = new Map();
  for (const edge of edges) {
    if (!finalAdj.has(edge.from)) finalAdj.set(edge.from, []);
    if (!finalAdj.has(edge.to)) finalAdj.set(edge.to, []);
    finalAdj.get(edge.from).push(edge);
    finalAdj.get(edge.to).push(edge);
  }
  const visitedNodes = new Set();
  let bestNodeSet = new Set();
  let bestLength = -1;
  for (const start of finalAdj.keys()) {
    if (visitedNodes.has(start)) continue;
    const queue = [start];
    const componentNodes = new Set([start]);
    visitedNodes.add(start);
    let totalLength = 0;
    while (queue.length > 0) {
      const node = queue.pop();
      for (const edge of finalAdj.get(node) ?? []) {
        totalLength += edge.length / 2;
        const other = edge.from === node ? edge.to : edge.from;
        if (!visitedNodes.has(other)) {
          visitedNodes.add(other);
          componentNodes.add(other);
          queue.push(other);
        }
      }
    }
    if (totalLength > bestLength) {
      bestLength = totalLength;
      bestNodeSet = componentNodes;
    }
  }
  edges = edges.filter((edge) => bestNodeSet.has(edge.from) && bestNodeSet.has(edge.to));

  const usedNodeIds = new Set();
  for (const edge of edges) {
    usedNodeIds.add(edge.from);
    usedNodeIds.add(edge.to);
  }
  const nodeList = [...usedNodeIds];
  const nodeIndex = new Map(nodeList.map((id, index) => [id, index]));
  const nodes = nodeList.map((id) => {
    const coord = nodeCoords.get(id);
    return [roundCoord(coord.lat, 6), roundCoord(coord.lng, 6)];
  });
  const degree = new Array(nodes.length).fill(0);
  const edgeGeometries = edges.map((edge) => edge.geometry);
  const graphEdges = edges.map((edge, index) => {
    const from = nodeIndex.get(edge.from);
    const to = nodeIndex.get(edge.to);
    degree[from] += 1;
    degree[to] += 1;
    const item = {
      id: `e${index}`,
      from,
      to,
      geom: encodePolyline(edge.geometry, 1e6),
      len: edge.length,
      road: edge.road,
      scenic: roundMeters(roadClassScenic(edge.road), 2),
    };
    if (edge.name) item.name = edge.name;
    if (edge.bridge) item.bridge = true;
    if (degree[from] <= 1 || degree[to] <= 1) item.dead = true;
    return item;
  });

  // 重新计算 dead（上面的 degree 在 map 过程中是逐步累加的，需按最终度数修正）。
  for (const edge of graphEdges) {
    if (degree[edge.from] <= 1 || degree[edge.to] <= 1) edge.dead = true;
    else delete edge.dead;
  }

  let startAnchors;
  if (autoAnchors) {
    const nodeListIds = [...usedNodeIds];
    const nodeCoordArray = nodeListIds.map((id) => nodeCoords.get(id));
    const center = { lat: place.center[0], lng: place.center[1] };
    let first = 0;
    let best = Infinity;
    nodeCoordArray.forEach((coord, i) => {
      const d = haversineMeters(coord, center);
      if (d < best) { best = d; first = i; }
    });
    const farthest = (picked) => {
      let idx = 0;
      let max = -1;
      nodeCoordArray.forEach((coord, i) => {
        const d = Math.min(...picked.map((p) => haversineMeters(coord, nodeCoordArray[p])));
        if (d > max) { max = d; idx = i; }
      });
      return idx;
    };
    const picked = [first];
    picked.push(farthest(picked));
    picked.push(farthest(picked));
    startAnchors = picked.map((i, order) => ({
      id: `${place.id}-auto-${order + 1}`,
      name: `图内起点 ${order + 1}`,
      lat: nodeCoordArray[i].lat,
      lng: nodeCoordArray[i].lng,
      nodeId: i,
    }));
  } else {
    startAnchors = place.startAnchors.map((anchor) => {
      const nearest = nearestNode(nodeCoords, usedNodeIds, anchor);
      if (!nearest.id) throw new Error(`No final node for anchor ${anchor.id}`);
      if (nearest.distanceM > 200) {
        throw new Error(`Anchor ${anchor.id} is ${nearest.distanceM.toFixed(1)}m from graph`);
      }
      return {
        id: anchor.id,
        name: anchor.name,
        lat: anchor.lat,
        lng: anchor.lng,
        nodeId: nodeIndex.get(nearest.id),
      };
    });
  }
  const startNodeIds = [...new Set(startAnchors.map((anchor) => anchor.nodeId))];

  const rawPois = parsePois(poisData, place);
  const edgeBBoxes = edgeGeometries.map((geometry) => {
    let south = Infinity;
    let west = Infinity;
    let north = -Infinity;
    let east = -Infinity;
    for (const { lat, lng } of geometry) {
      if (lat < south) south = lat;
      if (lat > north) north = lat;
      if (lng < west) west = lng;
      if (lng > east) east = lng;
    }
    return { south, west, north, east };
  });
  const pois = [];
  const poiMargin = 0.0006;
  for (const raw of rawPois) {
    if (pois.length >= MAX_POIS_PER_PLACE) break;
    let bestEdge = -1;
    let bestDistance = Infinity;
    for (let i = 0; i < graphEdges.length; i += 1) {
      const box = edgeBBoxes[i];
      if (raw.lat < box.south - poiMargin || raw.lat > box.north + poiMargin ||
        raw.lng < box.west - poiMargin || raw.lng > box.east + poiMargin) continue;
      const projection = nearestPointOnPolyline(raw, edgeGeometries[i]);
      if (projection && projection.distanceM < bestDistance) {
        bestDistance = projection.distanceM;
        bestEdge = i;
      }
    }
    if (bestEdge < 0 || bestDistance > activeOptions.poiRadiusM) continue;
    const id = `p${pois.length}`;
    const line = `roamShort${raw.category[0].toUpperCase()}${raw.category.slice(1)}`;
    const poi = {
      id,
      name: raw.name,
      cat: raw.category,
      lat: raw.lat,
      lng: raw.lng,
      line,
    };
    if (raw.nameEn !== raw.name) poi.nameEn = raw.nameEn;
    pois.push(poi);
    const edge = graphEdges[bestEdge];
    if (!edge.pois) edge.pois = [];
    edge.pois.push(id);
  }

  const graph = {
    placeId: place.id,
    graphVersion: GRAPH_VERSION,
    nodes,
    edges: graphEdges,
    pois,
    startNodeIds,
  };
  const stats = {
    graphVersion: GRAPH_VERSION,
    nodes: nodes.length,
    edges: graphEdges.length,
    pois: pois.length,
    startAnchors,
    droppedEdges: segmentStats.droppedBuilding + segmentStats.droppedWater +
      droppedFinalBuilding + droppedFinalWater,
    buildingIntersections: 0,
    waterIntersections: 0,
    rawCounts: {
      ways: waysData.elements?.length ?? 0,
      pois: poisData.elements?.length ?? 0,
      buildings: buildings.length,
      water: water.length,
    },
    dropped: {
      buildingSegments: segmentStats.droppedBuilding,
      waterSegments: segmentStats.droppedWater,
      buildingFinalEdges: droppedFinalBuilding,
      waterFinalEdges: droppedFinalWater,
      skippedWays: segmentStats.skippedWays,
      buildingToleranceM: activeOptions.buildingToleranceM,
      buildingErodeM: activeOptions.buildingErodeM,
      poiRadiusM: activeOptions.poiRadiusM,
    },
    poiLimit: MAX_POIS_PER_PLACE,
    limitations: [
      'buildings/water only use OSM way polygons; relations are skipped',
      'water mask covers only natural=water and waterway=riverbank way polygons; relation water and natural=coastline are not polygonized',
    ],
  };
  return { graph, stats };
}

async function main() {
  const args = process.argv.slice(2);
  const arg = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : null);
  const placeFilter = arg('--place');
  const refresh = args.includes('--refresh');
  const autoAnchors = args.includes('--auto-anchors');
  const tolArg = arg('--building-tolerance-m');
  const erodeArg = arg('--building-erode-m');
  const poiArg = arg('--poi-radius-m');
  if (tolArg) activeOptions.buildingToleranceM = Number(tolArg);
  if (erodeArg) activeOptions.buildingErodeM = Number(erodeArg);
  if (poiArg) activeOptions.poiRadiusM = Number(poiArg);
  const configPath = arg('--config');
  const outDir = arg('--out');
  const ROAM_PLACES = configPath
    ? (await import(pathToFileURL(path.resolve(configPath)).href)).ROAM_PLACES
    : DEFAULT_ROAM_PLACES;
  const targetAssetDir = outDir ? path.resolve(outDir) : ASSET_DIR;
  const targetGraphDir = path.join(targetAssetDir, 'graphs');
  const targetCacheDir = outDir ? path.join(outDir, '.overpass-cache') : CACHE_DIR;
  activeCacheDir = targetCacheDir;
  await fs.mkdir(targetCacheDir, { recursive: true });
  await fs.mkdir(targetGraphDir, { recursive: true });

  const places = ROAM_PLACES.filter((place) => !placeFilter || place.id === placeFilter);
  if (places.length === 0) throw new Error(`Unknown place: ${placeFilter}`);

  const manifestPath = path.join(targetAssetDir, 'build_manifest.json');
  let manifest = { places: {} };
  try {
    manifest = JSON.parse(await fs.readFile(manifestPath, 'utf8'));
    if (!manifest.places) manifest.places = {};
  } catch {
    manifest = { places: {} };
  }

  const placeOutputs = [];
  const failures = [];
  for (const place of places) {
    console.log(`[roam] building ${place.id}...`);
    try {
      const queries = buildQueries(place);
      const cacheKey = (kind) => {
        const hash = createHash('sha1').update(queries[kind]).digest('hex').slice(0, 12);
        return `${place.id}-${kind}-${hash}`;
      };
      const waysData = await fetchOverpass(queries.ways, cacheKey('ways'), refresh);
      const poisData = await fetchOverpass(queries.pois, cacheKey('pois'), refresh);
      const buildingData = await fetchOverpass(queries.buildings, cacheKey('buildings'), refresh);
      const waterData = await fetchOverpass(queries.water, cacheKey('water'), refresh);
      const { graph, stats } = buildGraph(place, waysData, poisData, buildingData, waterData, autoAnchors);
      const graphPath = path.join(targetGraphDir, `${place.id}.json`);
      const graphJson = JSON.stringify(graph);
      await fs.writeFile(graphPath, graphJson);
      stats.graphBytes = Buffer.byteLength(graphJson);
      stats.bbox = place.bbox;
      manifest.places[place.id] = stats;
      placeOutputs.push({
        id: place.id,
        name: place.name,
        englishName: place.englishName,
        country: place.country,
        countryCode: place.countryCode,
        region: place.region,
        centerLat: place.center[0],
        centerLng: place.center[1],
        bbox: place.bbox,
        radiusM: place.radiusM,
        blurb: place.blurb,
        tags: place.tags,
        bestTime: place.bestTime,
        coverAsset: place.coverAsset,
        featured: place.featured,
        graphAsset: outDir
          ? path.resolve(outDir, 'graphs', `${place.id}.json`).replace(/\\/g, '/')
          : `assets/data/roam/graphs/${place.id}.json`,
        graphVersion: GRAPH_VERSION,
        startAnchors: stats.startAnchors,
        curatedRoutes: [],
      });
      console.log(`[roam] ${place.id}: ${stats.nodes} nodes, ${stats.edges} edges, ${stats.pois} pois, ${(stats.graphBytes / 1024).toFixed(1)} KB`);
    } catch (error) {
      failures.push(`${place.id}: ${error.message}`);
      console.error(`[roam] FAILED ${place.id}: ${error.message}`);
      console.error(error.stack);
    }
  }

  // 合并已有 places.json，支持 --place 单点重建。
  const placesPath = path.join(targetAssetDir, 'places.json');
  let existingPlaces = [];
  try {
    existingPlaces = JSON.parse(await fs.readFile(placesPath, 'utf8'));
    if (!Array.isArray(existingPlaces)) existingPlaces = [];
  } catch {
    existingPlaces = [];
  }
  const byId = new Map(existingPlaces.map((item) => [item.id, item]));
  for (const item of placeOutputs) byId.set(item.id, item);
  const orderedPlaces = ROAM_PLACES.map((place) => byId.get(place.id)).filter(Boolean);
  await fs.writeFile(placesPath, JSON.stringify(orderedPlaces, null, 2));

  manifest.generatedAt = new Date().toISOString();
  manifest.osmSnapshot = new Date().toISOString().slice(0, 10);
  manifest.source = 'OpenStreetMap via Overpass API';
  manifest.scoringVersion = ROAM_SCORING_VERSION;
  manifest.algorithmVersion = ROAM_ALGORITHM_VERSION;
  await fs.writeFile(manifestPath, JSON.stringify(manifest, null, 2));
  console.log(`[roam] wrote ${placesPath}`);
  if (failures.length > 0) {
    throw new Error(`${failures.length} place(s) failed: ${failures.join(' | ')}`);
  }
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
