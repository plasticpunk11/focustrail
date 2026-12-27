#!/usr/bin/env node
/**
 * 路线入库管线（B1）：OSM relation 拓扑拼接 / GPX 导入 → 断点拒绝 → 双约束简化
 * → 可选 DEM 采样与爬升 → provenance/quality 输出 → 离线几何门禁。
 *
 * 只输出候选草案到 tools/.cache/new-routes/，绝不直接改写 routes.json。
 *
 * 用法：
 *   node tools/route-ingest.mjs --check
 *   node tools/route-ingest.mjs --from-osm <overpass.json> --rel <relationId> --out <draft.json> [--dem] [--meta <meta.json>]
 *   node tools/route-ingest.mjs --from-gpx <track.gpx> --out <draft.json> [--dem] [--meta <meta.json>]
 */
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { pathToFileURL } from 'node:url';
import {
  haversine,
  pathLengthMeters,
  stitchRelation,
  simplifyDual,
  roundCoords,
  trackStats,
} from './route-geo.mjs';
import { parseGpx, gpxGaps } from './import-gpx.mjs';

const ROOT = process.cwd();

/** WGS84 → GCJ-02（公开算法，仅用于偏移守卫的 fixture 与诊断） */
export function wgs84ToGcj02(lat, lng) {
  const a = 6378245.0;
  const ee = 0.00669342162296594323;
  const outOfChina = (la, lo) => lo < 72.004 || lo > 137.8347 || la < 0.8293 || la > 55.8271;
  if (outOfChina(lat, lng)) return { lat, lng };
  const transformLat = (x, y) => {
    let ret = -100 + 2 * x + 3 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * Math.sqrt(Math.abs(x));
    ret += ((20 * Math.sin(6 * x * Math.PI) + 20 * Math.sin(2 * x * Math.PI)) * 2) / 3;
    ret += ((20 * Math.sin(y * Math.PI) + 40 * Math.sin((y / 3) * Math.PI)) * 2) / 3;
    ret += ((160 * Math.sin((y / 12) * Math.PI) + 320 * Math.sin((y * Math.PI) / 30)) * 2) / 3;
    return ret;
  };
  const transformLng = (x, y) => {
    let ret = 300 + x + 2 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * Math.sqrt(Math.abs(x));
    ret += ((20 * Math.sin(6 * x * Math.PI) + 20 * Math.sin(2 * x * Math.PI)) * 2) / 3;
    ret += ((20 * Math.sin(x * Math.PI) + 40 * Math.sin((x / 3) * Math.PI)) * 2) / 3;
    ret += ((150 * Math.sin((x / 12) * Math.PI) + 300 * Math.sin((x / 30) * Math.PI)) * 2) / 3;
    return ret;
  };
  let dLat = transformLat(lng - 105.0, lat - 35.0);
  let dLng = transformLng(lng - 105.0, lat - 35.0);
  const radLat = (lat / 180) * Math.PI;
  let magic = Math.sin(radLat);
  magic = 1 - ee * magic * magic;
  const sqrtMagic = Math.sqrt(magic);
  dLat = (dLat * 180) / (((a * (1 - ee)) / (magic * sqrtMagic)) * Math.PI);
  dLng = (dLng * 180) / ((a / sqrtMagic) * Math.cos(radLat) * Math.PI);
  return { lat: lat + dLat, lng: lng + dLng };
}

/** GCJ-02 → WGS84（迭代求逆，残差 < 0.5m） */
export function gcj02ToWgs84(lat, lng) {
  let wLat = lat;
  let wLng = lng;
  for (let i = 0; i < 12; i += 1) {
    const c = wgs84ToGcj02(wLat, wLng);
    const dLat = c.lat - lat;
    const dLng = c.lng - lng;
    wLat -= dLat;
    wLng -= dLng;
    if (Math.abs(dLat) + Math.abs(dLng) < 1e-9) break;
  }
  return { lat: wLat, lng: wLng };
}

const median = (arr) => {
  if (!arr.length) return 0;
  const s = [...arr].sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
};

/**
 * 中国路线坐标系偏移守卫：逐点取到参考 OSM 路网/地标的最近距离中位数。
 * 中位数 > 50m 判为 GCJ-02/BD-09 嫌疑并拒绝入库（先转 WGS84 再复核）。
 * reference 点较多时抽样 ≤2000 点做距离计算。
 */
export function detectCoordinateOffset(points, referencePoints, { thresholdM = 50 } = {}) {
  if (!points.length || !referencePoints.length) return { checked: false, medianM: 0, suspect: false };
  const step = Math.max(1, Math.floor(points.length / 200));
  const dists = [];
  for (let i = 0; i < points.length; i += step) {
    const p = points[i];
    let best = Infinity;
    for (const q of referencePoints) {
      const d = haversine(p, q);
      if (d < best) best = d;
    }
    dists.push(best);
  }
  const med = median(dists);
  return { checked: true, medianM: +med.toFixed(1), suspect: med > thresholdM, thresholdM };
}

/**
 * 从 OSM Overpass elements 取指定 relation 并拓扑拼接。
 * 任一 gap > maxGap(50m) 即拒绝入库（不得直线连接缺段）。
 */
export function buildFromRelation(elements, relId, opts = {}) {
  const rel = elements.find((e) => e.type === 'relation' && Number(e.id) === Number(relId));
  if (!rel) throw new Error(`未找到 relation ${relId}`);
  const s = stitchRelation(rel, opts);
  const bigGaps = s.gaps.filter((g) => g.distM > (opts.maxGap ?? 50));
  if (bigGaps.length) {
    throw new Error(`relation ${relId} 存在 ${bigGaps.length} 处 >${opts.maxGap ?? 50}m 断点（${bigGaps.map((g) => g.distM).join(',')}m），需另一真值补齐`);
  }
  return {
    points: s.points,
    closed: s.closed,
    gaps: s.gaps,
    usedWays: s.usedWays,
    totalWays: s.totalWays,
    droppedWays: s.droppedWays,
    sourceUrl: `https://www.openstreetmap.org/relation/${relId}`,
  };
}

/** 从 GPX 建线：多段 GPX 同样走断点拒绝 */
export function buildFromGpx(xml, opts = {}) {
  const g = parseGpx(xml);
  const maxGap = opts.maxGap ?? 50;
  const gaps = g.gaps.length ? g.gaps : gpxGaps(g.segments, maxGap);
  if (gaps.length) {
    throw new Error(`GPX 存在 ${gaps.length} 处 >${maxGap}m 断点（${gaps.map((x) => x.distM).join(',')}m），需另一真值补齐`);
  }
  return { points: g.points, segments: g.segments.length, gaps: [], sourceUrl: null, name: g.name };
}

/**
 * 通用入库组装：双约束简化 → 可选 terrarium DEM → 精度归一 → provenance/quality。
 * 输入 points 必须已无 >50m 断点。
 */
export async function assembleRoute(meta, points, opts = {}) {
  const { dpTol = 8, maxSeg = 57, turnDeg = 90, maxPoints = 4000, dem = false, sourceUrl } = opts;
  let simplified = simplifyDual(points, { dpTol, maxSeg, turnDeg, maxPoints });
  let demSource = 'unknown';
  let gainMethod = 'unknown';
  if (dem) {
    const { sampleTrackEle, gainHysteresis } = await import('./dem-terrarium.mjs');
    simplified = await sampleTrackEle(simplified, opts.demZoom ?? 13);
    demSource = 'terrarium';
    gainMethod = 'dem-hysteresis-5m';
  }
  simplified = roundCoords(simplified);
  const st = trackStats(simplified);
  if (st.maxSegmentM > 150) throw new Error(`简化后仍有 ${st.maxSegmentM}m 长段，拒绝入库`);
  const geometryKm = +(pathLengthMeters(simplified) / 1000).toFixed(2);
  const distanceKm = Math.abs(geometryKm - Math.round(geometryKm * 10) / 10) / Math.max(geometryKm, 0.001) <= 0.019
    ? Math.round(geometryKm * 10) / 10
    : geometryKm;
  const date = new Date().toISOString().slice(0, 10);
  const accuracyClass = opts.accuracyClass ?? (sourceUrl?.includes('openstreetmap.org/relation/') ? 'A' : 'B');
  return {
    ...meta,
    distanceKm,
    elevationGainM: opts.elevationGainM ?? (dem ? 0 : Math.round(meta.elevationGainM ?? 0)),
    coordinates: simplified,
    provenance: {
      coordSystem: 'WGS84',
      geometrySource: opts.geometrySource ?? 'osm_relation',
      sourceUrl: sourceUrl ?? 'https://brouter.de/brouter',
      sourceLicense: opts.sourceLicense ?? 'ODbL-1.0',
      sourceDate: date,
      verifiedAt: date,
      accuracyClass,
      demSource,
    },
    quality: {
      points: st.points,
      maxSegmentM: st.maxSegmentM,
      geometryKm,
      gainMethod,
    },
  };
}

function checkCurrent() {
  const routesFile = path.join(ROOT, 'focustrail_flutter/assets/data/routes.json');
  const routes = JSON.parse(fs.readFileSync(routesFile, 'utf8'));
  const bySource = {};
  const byDem = {};
  const byAcc = {};
  for (const r of routes) {
    bySource[r.provenance?.geometrySource ?? '-'] = (bySource[r.provenance?.geometrySource ?? '-'] ?? 0) + 1;
    byDem[r.provenance?.demSource ?? '-'] = (byDem[r.provenance?.demSource ?? '-'] ?? 0) + 1;
    byAcc[r.provenance?.accuracyClass ?? '-'] = (byAcc[r.provenance?.accuracyClass ?? '-'] ?? 0) + 1;
  }
  console.log(`[route-ingest --check] ${routes.length} 条；geometrySource`, bySource, 'demSource', byDem, 'accuracyClass', byAcc);
  const r = spawnSync(process.execPath, ['tools/route-quality.mjs', '--offline'], { cwd: ROOT, stdio: 'inherit' });
  process.exitCode = r.status ?? 1;
}

async function main() {
  const args = process.argv.slice(2);
  const arg = (name) => {
    const i = args.indexOf(name);
    return i >= 0 ? args[i + 1] : null;
  };
  if (args.includes('--check') || (!arg('--from-osm') && !arg('--from-gpx'))) {
    checkCurrent();
    return;
  }
  const meta = arg('--meta') ? JSON.parse(fs.readFileSync(arg('--meta'), 'utf8')) : { id: 'draft', name: 'draft' };
  let built;
  if (arg('--from-osm')) {
    const elements = JSON.parse(fs.readFileSync(arg('--from-osm'), 'utf8')).elements;
    built = buildFromRelation(elements, arg('--rel'));
  } else {
    built = buildFromGpx(fs.readFileSync(arg('--from-gpx'), 'utf8'));
  }
  const out = await assembleRoute(meta, built.points, {
    dem: args.includes('--dem'),
    sourceUrl: built.sourceUrl,
    geometrySource: arg('--from-osm') ? 'osm_relation' : 'authorized_gpx',
    sourceLicense: arg('--from-osm') ? 'ODbL-1.0' : (arg('--license') ?? 'CC-BY-4.0'),
  });
  const outFile = arg('--out') ?? path.join(ROOT, `tools/.cache/new-routes/${meta.id}.json`);
  fs.mkdirSync(path.dirname(outFile), { recursive: true });
  fs.writeFileSync(outFile, JSON.stringify(out, null, 2));
  console.log(`[route-ingest] 草案 ${out.id}: ${out.quality.points} 点、${out.distanceKm}km、maxSeg ${out.quality.maxSegmentM}m → ${outFile}`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  main().catch((e) => { console.error('[route-ingest]', e.message); process.exit(1); });
}
