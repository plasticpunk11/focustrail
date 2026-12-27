// B1 管线合成 fixture 单测（纯离线、无网络）：node --test tools/route-ingest.test.mjs
import test from 'node:test';
import assert from 'node:assert/strict';
import { stitchRelation, simplifyDual, roundCoords, haversine } from './route-geo.mjs';
import { parseGpx } from './import-gpx.mjs';
import {
  buildFromRelation,
  wgs84ToGcj02,
  gcj02ToWgs84,
  detectCoordinateOffset,
} from './route-ingest.mjs';

const way = (ref, coords, role = '') => ({
  type: 'way',
  ref,
  role,
  geometry: coords.map(([lat, lon]) => ({ lat, lon })),
});
const rel = (id, members) => ({ type: 'relation', id, members });

test('反向 way 与重复 way：拓扑拼接为一条有序主链', () => {
  const r = rel(1, [
    way(11, [[0, 0], [0.001, 0]]),
    way(12, [[0.002, 0], [0.001, 0]]), // 反向
    way(13, [[0.002, 0], [0.001, 0]]), // 重复
  ]);
  const s = stitchRelation(r);
  assert.equal(s.gaps.length, 0);
  assert.ok(s.lengthM > 220 && s.lengthM < 224, `lengthM=${s.lengthM}`);
  assert.equal(s.points[0].lat, 0);
  assert.equal(s.points[s.points.length - 1].lat, 0.002);
});

test('环线：首尾显式闭合，不出现末点跳回起点的长段', () => {
  const r = rel(2, [
    way(21, [[0, 0], [0.001, 0]]),
    way(22, [[0.001, 0], [0.001, 0.001]]),
    way(23, [[0.001, 0.001], [0, 0.001]]),
    way(24, [[0, 0.001], [0, 0]]),
  ]);
  const s = stitchRelation(r);
  assert.equal(s.closed, true);
  assert.equal(s.gaps.length, 0);
  let maxSeg = 0;
  for (let i = 1; i < s.points.length; i += 1) {
    maxSeg = Math.max(maxSeg, haversine(s.points[i - 1], s.points[i]));
  }
  assert.ok(maxSeg < 200, `maxSeg=${maxSeg}`);
});

test('>50m 拓扑断点：拒绝入库而非直线连接', () => {
  const r = rel(3, [
    way(31, [[0, 0], [0.001, 0]]),
    way(32, [[0.004, 0], [0.005, 0]]), // 与第一段间隔 ~333m
  ]);
  assert.throws(
    () => buildFromRelation([r], 3),
    /断点/,
  );
});

test('支线 role=approach/alternative 被忽略', () => {
  const r = rel(4, [
    way(41, [[0, 0], [0.001, 0]]),
    way(42, [[0.001, 0], [0.002, 0]], 'approach'),
    way(43, [[0.001, 0], [0.001, 0.001]], 'alternative'),
  ]);
  const s = stitchRelation(r);
  assert.equal(s.usedWays, 1);
  assert.equal(s.droppedWays, 2);
});

test('双约束简化：maxSeg ≤60m 且保留回头弯顶点', () => {
  const pts = [];
  for (let i = 0; i < 40; i += 1) pts.push({ lat: 0.001 * i, lng: 0, ele: 100 });
  pts.push({ lat: 0.039, lng: 0.0005, ele: 100 }); // 尖锐回头弯
  for (let i = 39; i >= 0; i -= 1) pts.push({ lat: 0.001 * i, lng: 0.001, ele: 100 });
  const out = simplifyDual(roundCoords(pts), { dpTol: 8, maxSeg: 57, turnDeg: 90 });
  for (let i = 1; i < out.length; i += 1) {
    assert.ok(haversine(out[i - 1], out[i]) <= 60, `seg#${i} >60m`);
  }
  assert.ok(out.some((p) => Math.abs(p.lng - 0.0005) < 1e-4), '回头弯顶点被保留');
});

test('GPX 多 trkseg：解析并检测段间断点', () => {
  const xml = `<?xml version="1.0"?>
  <gpx version="1.1"><trk><name>T</name>
    <trkseg><trkpt lat="0" lon="0"><ele>10</ele></trkpt><trkpt lat="0.001" lon="0"><ele>20</ele></trkpt></trkseg>
    <trkseg><trkpt lat="0.006" lon="0"><ele>30</ele></trkpt><trkpt lat="0.007" lon="0"><ele>40</ele></trkpt></trkseg>
  </trk></gpx>`;
  const g = parseGpx(xml);
  assert.equal(g.coordSystem, 'WGS84');
  assert.equal(g.segments.length, 2);
  assert.equal(g.points.length, 4);
  assert.equal(g.gaps.length, 1);
  assert.ok(g.gaps[0].distM > 500);
});

test('GCJ-02 偏移守卫：检出 ~500m 系统偏移，逆转换后收敛到 WGS84', () => {
  const wgs = [];
  for (let i = 0; i < 12; i += 1) wgs.push({ lat: 27.1 + i * 0.001, lng: 114.1 });
  const gcj = wgs.map((p) => wgs84ToGcj02(p.lat, p.lng));
  const raw = detectCoordinateOffset(gcj, wgs);
  assert.equal(raw.suspect, true);
  assert.ok(raw.medianM > 200, `medianM=${raw.medianM}`);

  const fixed = gcj.map((p) => gcj02ToWgs84(p.lat, p.lng));
  const after = detectCoordinateOffset(fixed, wgs);
  assert.equal(after.suspect, false);
  assert.ok(after.medianM < 5, `medianM=${after.medianM}`);
});
