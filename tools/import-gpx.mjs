#!/usr/bin/env node
/**
 * GPX 导入（B1）：解析 trkseg / rtept 为 []; 记录分段断点，供 route-ingest 走同一质量门禁。
 *
 * 用法：
 *   import { parseGpx, gpxGaps } from './import-gpx.mjs';
 *   node tools/import-gpx.mjs --check <file.gpx> [--max-gap=50]
 *
 * 约定：只接受声明 WGS84 的 GPX（GPX 1.0/1.1 规范即 WGS84）；多段 GPX 不直接直线拼接，
 * 相邻段端点距离 > maxGap 记为断点，必须由另一真值补齐，否则拒绝入库。
 */
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { haversine, pathLengthMeters, roundCoords } from './route-geo.mjs';

function decodeEntities(s) {
  return String(s)
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&apos;/g, "'")
    .replace(/&amp;/g, '&');
}

function parsePoints(xml) {
  const out = [];
  // trkpt 与 rtept 同属 GPX WGS84 坐标；按出现顺序解析
  const re = /<(trkpt|rtept)\b([^>]*)>([\s\S]*?)<\/\1>/gi;
  let m;
  while ((m = re.exec(xml)) !== null) {
    const lat = Number(/lat="([^"]+)"/i.exec(m[2])?.[1]);
    const lng = Number(/lon="([^"]+)"/i.exec(m[2])?.[1]);
    if (!Number.isFinite(lat) || !Number.isFinite(lng)) continue;
    const eleRaw = /<ele>\s*([-+0-9.eE]+)\s*<\/ele>/i.exec(m[3])?.[1];
    const ele = eleRaw === undefined ? 0 : Number(eleRaw);
    out.push({ lat, lng, ele: Number.isFinite(ele) ? ele : 0 });
  }
  return out;
}

/** 解析 GPX，按 <trkseg> 分段；无 trkseg 时按单个全长路段处理 */
export function parseGpx(xml) {
  if (typeof xml !== 'string' || !xml.includes('<gpx')) throw new Error('非 GPX 文档');
  const nameMatch = /<name>\s*([\s\S]*?)\s*<\/name>/i.exec(xml);
  const name = nameMatch ? decodeEntities(nameMatch[1].trim()) : null;
  const segments = [];
  const segRe = /<trkseg\b[^>]*>([\s\S]*?)<\/trkseg>/gi;
  let m;
  while ((m = segRe.exec(xml)) !== null) {
    const pts = parsePoints(m[1]);
    if (pts.length >= 2) segments.push(pts);
  }
  if (!segments.length) {
    const all = parsePoints(xml);
    if (all.length >= 2) segments.push(all);
  }
  if (!segments.length) throw new Error('GPX 无有效轨迹点');
  const points = segments.flat();
  return {
    name,
    coordSystem: 'WGS84',
    segments,
    points: roundCoords(points),
    gaps: gpxGaps(segments),
    lengthM: pathLengthMeters(points),
  };
}

/** 段间断点检测：相邻 trkseg 端点距离 > maxGap 记为 gap（不自动直线连接） */
export function gpxGaps(segments, maxGap = 50) {
  const gaps = [];
  for (let i = 1; i < segments.length; i += 1) {
    const a = segments[i - 1][segments[i - 1].length - 1];
    const b = segments[i][0];
    const distM = haversine(a, b);
    if (distM > maxGap) gaps.push({ segmentIndex: i, distM: Math.round(distM), from: a, to: b });
  }
  return gaps;
}

export function readGpx(file, maxGap = 50) {
  const xml = fs.readFileSync(file, 'utf8');
  return parseGpx(xml);
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  const args = process.argv.slice(2);
  const check = args.indexOf('--check');
  if (check < 0 || !args[check + 1]) {
    console.error('用法：node tools/import-gpx.mjs --check <file.gpx> [--max-gap=50]');
    process.exit(1);
  }
  const gapArg = args.find((a) => a.startsWith('--max-gap='));
  const maxGap = gapArg ? Number(gapArg.split('=')[1]) : 50;
  const g = readGpx(args[check + 1], maxGap);
  console.log({
    name: g.name,
    coordSystem: g.coordSystem,
    segments: g.segments.length,
    points: g.points.length,
    lengthKm: +(g.lengthM / 1000).toFixed(2),
    gaps: g.gaps.map((x) => ({ segmentIndex: x.segmentIndex, distM: x.distM })),
  });
  if (g.gaps.length) {
    console.error(`[import-gpx] 发现 ${g.gaps.length} 处 >${maxGap}m 断点，禁止直接直线拼接，需另一真值补齐`);
    process.exitCode = 1;
  }
}
