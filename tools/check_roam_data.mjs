// 校验漫游烘焙产物：schema、坐标、连通性、边几何、POI 吸附、建筑/水面校验记录、包体预算。
// 用法：node tools/check_roam_data.mjs
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  bboxContains,
  decodePolyline,
  haversineMeters,
  nearestPointOnPolyline,
  polylineLength,
} from './roam_geo.mjs';
import { ALLOWED_HIGHWAYS, ROAM_ALGORITHM_VERSION, ROAM_SCORING_VERSION } from './roam_scoring.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, '..');
const ASSET_DIR = path.join(ROOT, 'focustrail_flutter', 'assets', 'data', 'roam');
const dirArg = process.argv.indexOf('--dir');
const TARGET_ASSET_DIR = dirArg >= 0 ? path.resolve(process.argv[dirArg + 1]) : ASSET_DIR;
const MAX_GRAPH_BYTES = 600 * 1024;
const MAX_SEGMENT_M = 80;
const DEFAULT_MAX_POI_DISTANCE_M = 50;
const MIN_WALKABLE_KM = 20;
const MIN_POI_COUNT = 100;
const MIN_POI_CATEGORIES = 6;
const checkPoiArg = process.argv.indexOf('--poi-radius-m');
const CHECK_MAX_POI_DISTANCE_M = checkPoiArg >= 0 ? Number(process.argv[checkPoiArg + 1]) : DEFAULT_MAX_POI_DISTANCE_M;
const POI_CATEGORIES = new Set(['cafe', 'bakery', 'bookshop', 'sight', 'heritage', 'museum', 'park', 'food', 'bar', 'sweets', 'shop', 'culture']);

const errors = [];
const warnings = [];
const fail = (placeId, message) => errors.push(`${placeId}: ${message}`);
const warn = (placeId, message) => warnings.push(`${placeId}: ${message}`);

async function readJson(filePath) {
  return JSON.parse(await fs.readFile(filePath, 'utf8'));
}

function checkPlace(place, manifestPlace) {
  const id = place.id ?? '<unknown>';
  if (!id || typeof id !== 'string') fail(id, 'missing id');
  if (!place.name || !place.englishName) fail(id, 'missing name/englishName');
  if (!place.graphAsset) fail(id, 'missing graphAsset');
  if (!place.bbox) fail(id, 'missing bbox');
  if (!Array.isArray(place.startAnchors) || place.startAnchors.length === 0) {
    fail(id, 'missing startAnchors');
  } else if (place.startAnchors.length < 3) {
    fail(id, 'expected at least 3 startAnchors');
  }
  if (!manifestPlace) fail(id, 'missing manifest entry');
  if (manifestPlace) {
    if (manifestPlace.buildingIntersections !== 0) fail(id, 'buildingIntersections != 0');
    if (manifestPlace.waterIntersections !== 0) fail(id, 'waterIntersections != 0');
    if (manifestPlace.graphVersion !== place.graphVersion) fail(id, 'manifest graphVersion mismatch');
    if (manifestPlace.graphBytes > MAX_GRAPH_BYTES) {
      fail(id, `graphBytes ${manifestPlace.graphBytes} > ${MAX_GRAPH_BYTES}`);
    }
    if (!manifestPlace.dropped ||
      !Number.isFinite(manifestPlace.dropped.buildingToleranceM) ||
      !Number.isFinite(manifestPlace.dropped.buildingErodeM) ||
      !Number.isFinite(manifestPlace.dropped.poiRadiusM)) {
      warn(id, 'manifest missing bake params (buildingToleranceM/buildingErodeM/poiRadiusM)');
    }
  }
  if (place.bbox) {
    const { south, west, north, east } = place.bbox;
    if (!(south < north && west < east)) fail(id, 'invalid bbox');
    if (!bboxContains(place.bbox, place.centerLat, place.centerLng)) fail(id, 'center outside bbox');
    for (const anchor of place.startAnchors ?? []) {
      if (!bboxContains(place.bbox, anchor.lat, anchor.lng)) {
        fail(id, `anchor ${anchor.id} outside bbox`);
      }
    }
  }
}

function checkGraph(place, graph, manifestPlace) {
  const id = place.id;
  if (graph.placeId !== id) fail(id, 'graph placeId mismatch');
  if (graph.graphVersion !== place.graphVersion) fail(id, 'graph graphVersion mismatch');
  if (!Array.isArray(graph.nodes) || graph.nodes.length === 0) {
    fail(id, 'graph has no nodes');
    return;
  }
  if (!Array.isArray(graph.edges) || graph.edges.length === 0) {
    fail(id, 'graph has no edges');
    return;
  }
  if (!Array.isArray(graph.pois)) fail(id, 'graph pois is not an array');
  if (!Array.isArray(graph.startNodeIds) || graph.startNodeIds.length === 0) {
    fail(id, 'graph has no startNodeIds');
  }

  const nodeCount = graph.nodes.length;
  for (let i = 0; i < nodeCount; i += 1) {
    const node = graph.nodes[i];
    if (!Array.isArray(node) || node.length !== 2) {
      fail(id, `node ${i} malformed`);
      continue;
    }
    const [lat, lng] = node;
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) fail(id, `node ${i} non-finite`);
    if (place.bbox && !bboxContains(place.bbox, lat, lng)) fail(id, `node ${i} outside bbox`);
  }

  const edgeIds = new Set();
  const adjacency = new Map();
  const degree = new Array(nodeCount).fill(0);
  let totalLength = 0;
  let maxSegment = 0;
  for (const edge of graph.edges) {
    if (!edge.id || edgeIds.has(edge.id)) fail(id, `duplicate/missing edge id ${edge.id}`);
    edgeIds.add(edge.id);
    if (!Number.isInteger(edge.from) || !Number.isInteger(edge.to) ||
      edge.from < 0 || edge.from >= nodeCount || edge.to < 0 || edge.to >= nodeCount) {
      fail(id, `edge ${edge.id} invalid endpoints`);
      continue;
    }
    if (!ALLOWED_HIGHWAYS.includes(edge.road)) fail(id, `edge ${edge.id} invalid road ${edge.road}`);
    if (!(edge.len > 0)) fail(id, `edge ${edge.id} invalid len`);
    if (typeof edge.geom !== 'string' || edge.geom.length === 0) {
      fail(id, `edge ${edge.id} missing geom`);
      continue;
    }
    let geometry;
    try {
      geometry = decodePolyline(edge.geom, 1e6);
    } catch (error) {
      fail(id, `edge ${edge.id} geom decode failed: ${error.message}`);
      continue;
    }
    if (geometry.length < 2) {
      fail(id, `edge ${edge.id} geometry < 2 points`);
      continue;
    }
    const startNode = graph.nodes[edge.from];
    const endNode = graph.nodes[edge.to];
    if (haversineMeters(geometry[0], { lat: startNode[0], lng: startNode[1] }) > 1.5) {
      fail(id, `edge ${edge.id} start does not match from node`);
    }
    if (haversineMeters(geometry[geometry.length - 1], { lat: endNode[0], lng: endNode[1] }) > 1.5) {
      fail(id, `edge ${edge.id} end does not match to node`);
    }
    for (let i = 1; i < geometry.length; i += 1) {
      const spacing = haversineMeters(geometry[i - 1], geometry[i]);
      if (spacing > maxSegment) maxSegment = spacing;
      if (spacing > MAX_SEGMENT_M + 0.5) {
        fail(id, `edge ${edge.id} segment ${i} spacing ${spacing.toFixed(1)}m > ${MAX_SEGMENT_M}m`);
      }
    }
    const measured = polylineLength(geometry);
    if (Math.abs(measured - edge.len) > Math.max(2, measured * 0.03)) {
      fail(id, `edge ${edge.id} len ${edge.len} vs measured ${measured.toFixed(1)}`);
    }
    totalLength += edge.len;
    degree[edge.from] += 1;
    degree[edge.to] += 1;
    if (!adjacency.has(edge.from)) adjacency.set(edge.from, []);
    if (!adjacency.has(edge.to)) adjacency.set(edge.to, []);
    adjacency.get(edge.from).push(edge.to);
    adjacency.get(edge.to).push(edge.from);
    if (edge.dead === true && degree[edge.from] > 1 && degree[edge.to] > 1) {
      // degree 是逐步累加的，这里只做最终检查。
    }
    if (edge.pois !== undefined && !Array.isArray(edge.pois)) {
      fail(id, `edge ${edge.id} pois not array`);
    }
  }

  for (const edge of graph.edges) {
    if (!Number.isInteger(edge.from) || !Number.isInteger(edge.to)) continue;
    const shouldBeDead = degree[edge.from] <= 1 || degree[edge.to] <= 1;
    if (shouldBeDead !== (edge.dead === true)) {
      fail(id, `edge ${edge.id} dead flag mismatch`);
    }
  }

  const startNodeIds = Array.isArray(graph.startNodeIds) ? graph.startNodeIds : [];
  for (const nodeId of startNodeIds) {
    if (!Number.isInteger(nodeId) || nodeId < 0 || nodeId >= nodeCount) {
      fail(id, `invalid startNodeId ${nodeId}`);
    }
  }
  const anchorNodeIds = new Set();
  for (const anchor of place.startAnchors ?? []) {
    if (!Number.isInteger(anchor.nodeId) || anchor.nodeId < 0 || anchor.nodeId >= nodeCount) {
      fail(id, `anchor ${anchor.id} invalid nodeId`);
      continue;
    }
    anchorNodeIds.add(anchor.nodeId);
    if (!startNodeIds.includes(anchor.nodeId)) {
      fail(id, `anchor ${anchor.id} nodeId not in startNodeIds`);
    }
    const node = graph.nodes[anchor.nodeId];
    const distance = haversineMeters({ lat: anchor.lat, lng: anchor.lng }, { lat: node[0], lng: node[1] });
    if (distance > 200) fail(id, `anchor ${anchor.id} ${distance.toFixed(1)}m from graph`);
  }

  // 连通性：从第一个 startNodeId 出发应覆盖全部节点。
  if (startNodeIds.length > 0 && Number.isInteger(startNodeIds[0])) {
    const visited = new Set([startNodeIds[0]]);
    const queue = [startNodeIds[0]];
    while (queue.length > 0) {
      const node = queue.pop();
      for (const next of adjacency.get(node) ?? []) {
        if (!visited.has(next)) {
          visited.add(next);
          queue.push(next);
        }
      }
    }
    if (visited.size !== nodeCount) {
      fail(id, `graph disconnected: ${visited.size}/${nodeCount} reachable`);
    }
  }

  const poiIds = new Set();
  const poiById = new Map();
  for (const poi of graph.pois ?? []) {
    if (!poi.id || poiIds.has(poi.id)) fail(id, `duplicate/missing poi id ${poi.id}`);
    poiIds.add(poi.id);
    poiById.set(poi.id, poi);
    if (!poi.name) fail(id, `poi ${poi.id} missing name`);
    if (!POI_CATEGORIES.has(poi.cat)) fail(id, `poi ${poi.id} invalid category ${poi.cat}`);
    if (!Number.isFinite(poi.lat) || !Number.isFinite(poi.lng)) fail(id, `poi ${poi.id} invalid coords`);
    if (place.bbox && !bboxContains(place.bbox, poi.lat, poi.lng)) {
      fail(id, `poi ${poi.id} outside bbox`);
    }
    if (!poi.line || !poi.line.startsWith('roamShort')) fail(id, `poi ${poi.id} invalid line key`);
  }

  const attached = new Map();
  let maxPoiDistance = 0;
  for (const edge of graph.edges) {
    if (!Array.isArray(edge.pois)) continue;
    let geometry;
    try {
      geometry = decodePolyline(edge.geom, 1e6);
    } catch {
      continue;
    }
    for (const poiId of edge.pois) {
      if (!poiById.has(poiId)) {
        fail(id, `edge ${edge.id} references unknown poi ${poiId}`);
        continue;
      }
      if (attached.has(poiId)) {
        fail(id, `poi ${poiId} attached to multiple edges`);
      }
      attached.set(poiId, edge.id);
      const poi = poiById.get(poiId);
      const projection = nearestPointOnPolyline({ lat: poi.lat, lng: poi.lng }, geometry);
      if (!projection) {
        fail(id, `poi ${poiId} projection failed`);
        continue;
      }
      if (projection.distanceM > maxPoiDistance) maxPoiDistance = projection.distanceM;
      if (projection.distanceM > CHECK_MAX_POI_DISTANCE_M + 0.5) {
        fail(id, `poi ${poiId} distance ${projection.distanceM.toFixed(1)}m > ${CHECK_MAX_POI_DISTANCE_M}m`);
      }
    }
  }
  for (const poiId of poiIds) {
    if (!attached.has(poiId)) fail(id, `poi ${poiId} not attached to any edge`);
  }

  const poiCount = (graph.pois ?? []).length;
  const poiCategories = new Set((graph.pois ?? []).map((poi) => poi.cat)).size;
  const totalKm = totalLength / 1000;
  if (totalKm < MIN_WALKABLE_KM) {
    fail(id, `walkable length ${totalKm.toFixed(1)} km < ${MIN_WALKABLE_KM} km`);
  }
  if (poiCount < MIN_POI_COUNT) {
    fail(id, `poi count ${poiCount} < ${MIN_POI_COUNT}`);
  }
  if (poiCategories < MIN_POI_CATEGORIES) {
    fail(id, `poi categories ${poiCategories} < ${MIN_POI_CATEGORIES}`);
  }

  if (manifestPlace) {
    if (manifestPlace.nodes !== nodeCount) fail(id, 'manifest node count mismatch');
    if (manifestPlace.edges !== graph.edges.length) fail(id, 'manifest edge count mismatch');
    if (manifestPlace.pois !== poiCount) fail(id, 'manifest poi count mismatch');
  }

  return {
    nodes: nodeCount,
    edges: graph.edges.length,
    pois: poiCount,
    poiCategories,
    totalKm,
    maxSegment,
    maxPoiDistance,
    startAnchors: anchorNodeIds.size,
  };
}

async function main() {
  const placesPath = path.join(TARGET_ASSET_DIR, 'places.json');
  const manifestPath = path.join(TARGET_ASSET_DIR, 'build_manifest.json');
  let places;
  let manifest;
  try {
    places = await readJson(placesPath);
    manifest = await readJson(manifestPath);
  } catch (error) {
    console.error(`[roam-check] failed to read assets: ${error.message}`);
    process.exit(1);
  }
  if (!Array.isArray(places) || places.length === 0) {
    console.error('[roam-check] places.json must be a non-empty array');
    process.exit(1);
  }
  if (manifest.scoringVersion !== ROAM_SCORING_VERSION) {
    fail('manifest', `scoringVersion ${manifest.scoringVersion} != ${ROAM_SCORING_VERSION}`);
  }
  if (manifest.algorithmVersion !== ROAM_ALGORITHM_VERSION) {
    fail('manifest', `algorithmVersion ${manifest.algorithmVersion} != ${ROAM_ALGORITHM_VERSION}`);
  }
  if (!manifest.osmSnapshot) fail('manifest', 'missing osmSnapshot');
  if (!manifest.places) fail('manifest', 'missing places');

  const seenIds = new Set();
  const summaries = [];
  for (const place of places) {
    if (seenIds.has(place.id)) fail(place.id, 'duplicate place id');
    seenIds.add(place.id);
    const manifestPlace = manifest.places?.[place.id];
    checkPlace(place, manifestPlace);
    const graphPath = path.isAbsolute(place.graphAsset)
      ? place.graphAsset
      : path.join(ROOT, 'focustrail_flutter', place.graphAsset);
    let graph;
    try {
      graph = await readJson(graphPath);
    } catch (error) {
      fail(place.id, `failed to read graph: ${error.message}`);
      continue;
    }
    const stat = await fs.stat(graphPath);
    if (stat.size > MAX_GRAPH_BYTES) {
      fail(place.id, `graph file ${stat.size} bytes > ${MAX_GRAPH_BYTES}`);
    }
    if (manifestPlace && manifestPlace.graphBytes !== stat.size) {
      warn(place.id, `manifest graphBytes ${manifestPlace.graphBytes} != actual ${stat.size}`);
    }
    const summary = checkGraph(place, graph, manifestPlace);
    summaries.push({ id: place.id, ...summary, bytes: stat.size });
  }

  console.log(
    '[roam-check] note: water mask covers only natural=water and waterway=riverbank way polygons; ' +
    'relation water and natural=coastline are not polygonized',
  );
  for (const summary of summaries) {
    console.log(
      `[roam-check] ${summary.id}: ${summary.nodes} nodes, ${summary.edges} edges, ` +
      `${summary.pois} pois (${summary.poiCategories} categories), ${(summary.bytes / 1024).toFixed(1)} KB, ` +
      `${summary.totalKm.toFixed(1)} km, max segment ${summary.maxSegment.toFixed(1)}m, ` +
      `max POI ${summary.maxPoiDistance.toFixed(1)}m, anchors ${summary.startAnchors}`,
    );
  }
  for (const message of warnings) console.warn(`[roam-check] warn: ${message}`);
  if (errors.length > 0) {
    for (const message of errors) console.error(`[roam-check] error: ${message}`);
    console.error(`[roam-check] FAILED with ${errors.length} error(s)`);
    process.exit(1);
  }
  console.log(`[roam-check] OK (${summaries.length} places, 0 errors)`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
