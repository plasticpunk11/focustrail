#!/usr/bin/env node
/**
 * 路线数据质量门禁（离线、确定性、秒级；供 CI 与本地使用）。
 *
 * 检查项与阈值（docs/new-routes-20-execution-plan.md §4.7）：
 *   单段长度：>150m WARN；>300m FAIL；> max(120m, 5×相邻 10 段中位数) 判跳跃 FAIL
 *   几何/声明里程比：0.98–1.02，超出 FAIL
 *   环线闭合：首尾 ≤300m 且末段 >300m FAIL
 *   连续重复点：0m 段 WARN
 *   海拔坡度：单段 |Δele|/长度 >1.2 或 |Δele| >250m FAIL
 *   里程碑：首 0、严格递增、相邻 ≥0.5km、末项 = distanceKm ±0.1 且 isFinish FAIL
 *   自交：非相邻段相交次数（仅报告）
 *   覆盖：与现有路线重合 >30% 里程 WARN
 *   数据量：单条 ≤4000 点、全库 ≤60000 点（B2/B3 扩容后预算，routes.json ≤2.5MB）
 *   契约 v2：provenance.coordSystem === WGS84，quality.points/maxSegmentM 与实际一致
 *
 * 用法：
 *   node tools/route-quality.mjs --offline [--only=id1,id2] [--json]
 * 退出码：存在 FAIL → 1；否则 0（WARN 不阻断，仅自交/覆盖类 WARN 允许存在）。
 */
import fs from 'node:fs';
import path from 'node:path';
import { haversine, pointToSegmentMeters, trackStats } from './route-geo.mjs';

const ROOT = process.cwd();
const ROUTES_JSON = path.join(ROOT, 'focustrail_flutter/assets/data/routes.json');
const argv = process.argv.slice(2);
const onlyArg = argv.find((a) => a.startsWith('--only='));
const ONLY = onlyArg ? new Set(onlyArg.slice('--only='.length).split(',').map((s) => s.trim())) : null;
const JSON_OUT = argv.includes('--json');

const median = (arr) => {
  if (!arr.length) return 0;
  const s = [...arr].sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
};

function segIntersect(a, b, c, d) {
  const orient = (p, q, r) => (q.lng - p.lng) * (r.lat - p.lat) - (q.lat - p.lat) * (r.lng - p.lng);
  const o1 = orient(a, b, c);
  const o2 = orient(a, b, d);
  const o3 = orient(c, d, a);
  const o4 = orient(c, d, b);
  return o1 * o2 < 0 && o3 * o4 < 0;
}

/** 非相邻段自交计数（网格加速，仅报告） */
function countSelfIntersections(pts) {
  const segs = [];
  let minLat = Infinity;
  let maxLat = -Infinity;
  let minLng = Infinity;
  let maxLng = -Infinity;
  for (let i = 1; i < pts.length; i++) {
    const a = pts[i - 1];
    const b = pts[i];
    segs.push({ i, a, b });
    if (a.lat < minLat) minLat = a.lat;
    if (a.lat > maxLat) maxLat = a.lat;
    if (a.lng < minLng) minLng = a.lng;
    if (a.lng > maxLng) maxLng = a.lng;
  }
  if (segs.length < 3) return 0;
  const span = Math.max(maxLat - minLat, maxLng - minLng) || 0.001;
  const cell = Math.max(span / 64, 0.0005);
  const grid = new Map();
  const key = (x, y) => `${x},${y}`;
  const cellsOf = (s) => {
    const x0 = Math.floor((Math.min(s.a.lat, s.b.lat) - minLat) / cell);
    const x1 = Math.floor((Math.max(s.a.lat, s.b.lat) - minLat) / cell);
    const y0 = Math.floor((Math.min(s.a.lng, s.b.lng) - minLng) / cell);
    const y1 = Math.floor((Math.max(s.a.lng, s.b.lng) - minLng) / cell);
    const out = [];
    for (let x = x0; x <= x1; x++) for (let y = y0; y <= y1; y++) out.push(key(x, y));
    return out;
  };
  let count = 0;
  const seen = new Set();
  for (const s of segs) {
    const cells = cellsOf(s);
    for (const c of cells) {
      const list = grid.get(c);
      if (list) {
        for (const o of list) {
          if (Math.abs(o.i - s.i) <= 1) continue; // 相邻段共享端点
          const pk = o.i < s.i ? `${o.i}-${s.i}` : `${s.i}-${o.i}`;
          if (seen.has(pk)) continue;
          if (segIntersect(o.a, o.b, s.a, s.b)) { seen.add(pk); count++; }
        }
      }
    }
    for (const c of cells) {
      if (!grid.has(c)) grid.set(c, []);
      grid.get(c).push(s);
    }
  }
  return count;
}

/** 与其它路线重合比例（采样 100m，距其它路线 ≤50m 记重合） */
function buildCoverageIndex(routes) {
  const cell = 0.002;
  const grid = new Map();
  const key = (x, y) => `${x},${y}`;
  for (const r of routes) {
    const pts = r.coordinates;
    for (let i = 1; i < pts.length; i++) {
      const a = pts[i - 1];
      const b = pts[i];
      const x0 = Math.floor(Math.min(a.lat, b.lat) / cell);
      const x1 = Math.floor(Math.max(a.lat, b.lat) / cell);
      const y0 = Math.floor(Math.min(a.lng, b.lng) / cell);
      const y1 = Math.floor(Math.max(a.lng, b.lng) / cell);
      const seg = { id: r.id, a, b };
      for (let x = x0; x <= x1; x++) for (let y = y0; y <= y1; y++) {
        const k = key(x, y);
        if (!grid.has(k)) grid.set(k, []);
        grid.get(k).push(seg);
      }
    }
  }
  return { grid, cell, key };
}
function overlapRatio(route, index) {
  const pts = route.coordinates;
  if (pts.length < 2) return 0;
  let total = 0;
  let covered = 0;
  const { grid, cell, key } = index;
  for (let i = 1; i < pts.length; i++) {
    const a = pts[i - 1];
    const b = pts[i];
    const d = haversine(a, b);
    if (d < 1) continue;
    total += d;
    const x = Math.floor(((a.lat + b.lat) / 2) / cell);
    const y = Math.floor(((a.lng + b.lng) / 2) / cell);
    let hit = false;
    for (let dx = -1; dx <= 1 && !hit; dx++) {
      for (let dy = -1; dy <= 1 && !hit; dy++) {
        const list = grid.get(key(x + dx, y + dy));
        if (!list) continue;
        for (const s of list) {
          if (s.id === route.id) continue;
          if (pointToSegmentMeters(a, s.a, s.b) <= 50 || pointToSegmentMeters(b, s.a, s.b) <= 50) { hit = true; break; }
        }
      }
    }
    if (hit) covered += d;
  }
  return total ? covered / total : 0;
}

function checkRoute(route) {
  const issues = [];
  const fails = [];
  const warns = [];
  const pushFail = (m) => { fails.push(m); issues.push({ level: 'FAIL', msg: m }); };
  const pushWarn = (m) => { warns.push(m); issues.push({ level: 'WARN', msg: m }); };
  const pts = route.coordinates ?? [];
  if (pts.length < 2) pushFail(`坐标点不足（${pts.length}）`);
  for (const p of pts) {
    if (!(p.lat >= -90 && p.lat <= 90) || !(p.lng >= -180 && p.lng <= 180)) { pushFail('坐标越界'); break; }
    if (!Number.isFinite(p.ele)) { pushFail('海拔非数值'); break; }
  }
  const st = trackStats(pts);
  const declKm = route.distanceKm;
  if (!(declKm > 0)) pushFail('distanceKm 必须 > 0');
  if (!(route.elevationGainM > 0)) pushFail('elevationGainM 必须 > 0');
  if (route.provenance?.coordSystem !== 'WGS84') pushFail('provenance.coordSystem 必须为 WGS84');
  if (pts.length > 4000) pushFail(`点数 ${pts.length} > 4000`);
  if (route.quality) {
    if (route.quality.points !== pts.length) pushWarn(`quality.points ${route.quality.points} ≠ 实际 ${pts.length}`);
    if (Math.abs((route.quality.maxSegmentM ?? 0) - st.maxSegmentM) > 1) {
      pushWarn(`quality.maxSegmentM ${route.quality.maxSegmentM} ≠ 实测 ${st.maxSegmentM}`);
    }
  }

  // 单段长度 + 跳跃检测
  const segs = [];
  for (let i = 1; i < pts.length; i++) segs.push(haversine(pts[i - 1], pts[i]));
  let jumpCount = 0;
  for (let i = 0; i < segs.length; i++) {
    const d = segs[i];
    if (d > 300) { pushFail(`单段 ${Math.round(d)}m > 300m @#${i + 1}`); continue; }
    if (d > 150) pushWarn(`单段 ${Math.round(d)}m > 150m @#${i + 1}`);
    if (d > 120) {
      const near = [];
      for (let j = Math.max(0, i - 10); j <= Math.min(segs.length - 1, i + 10); j++) if (j !== i) near.push(segs[j]);
      if (near.length >= 3) {
        const med = median(near);
        if (d > Math.max(120, 5 * med)) { pushFail(`疑似跳跃段 ${Math.round(d)}m（邻域中位 ${Math.round(med)}m）@#${i + 1}`); jumpCount++; }
      }
    }
  }

  // 几何/声明比
  const geoKm = st.geometryKm;
  const ratio = declKm > 0 ? geoKm / declKm : 0;
  if (declKm > 0 && (ratio < 0.98 || ratio > 1.02)) pushFail(`几何 ${geoKm}km / 声明 ${declKm}km = ${ratio.toFixed(3)}（需 0.98–1.02）`);

  // 环线闭合
  if (pts.length > 2) {
    const closeD = haversine(pts[0], pts[pts.length - 1]);
    const lastSeg = segs[segs.length - 1] ?? 0;
    if (closeD <= 300 && lastSeg > 300) pushFail(`环线首尾 ${Math.round(closeD)}m 但末段 ${Math.round(lastSeg)}m（未显式闭合）`);
  }

  // 连续重复点
  const zeroSegs = segs.filter((d) => d < 0.05).length;
  if (zeroSegs > 0) pushWarn(`连续重复点 ${zeroSegs} 处`);

  // 海拔坡度
  let maxSlope = 0;
  let maxJump = 0;
  for (let i = 1; i < pts.length; i++) {
    const d = segs[i - 1];
    const de = Math.abs((pts[i].ele ?? 0) - (pts[i - 1].ele ?? 0));
    if (de > maxJump) maxJump = de;
    if (d > 0.5 && de / d > maxSlope) maxSlope = de / d;
    if (d > 0.5 && de / d > 1.2) pushFail(`海拔坡度 ${(de / d).toFixed(2)} > 1.2 @#${i}`);
    if (de > 250) pushFail(`海拔跳变 ${Math.round(de)}m > 250m @#${i}`);
  }

  // 里程碑
  const ms = route.milestones ?? [];
  if (!ms.length) pushFail('缺少里程碑');
  else {
    if (ms[0].km !== 0) pushFail('首个里程碑 km 非 0');
    for (let i = 1; i < ms.length; i++) {
      if (!(ms[i].km > ms[i - 1].km)) pushFail(`里程碑 km 非递增 @#${i}`);
      if (ms[i].km - ms[i - 1].km < 0.5 - 1e-9) pushFail(`里程碑间距 ${(ms[i].km - ms[i - 1].km).toFixed(2)}km < 0.5km @#${i}`);
    }
    const last = ms[ms.length - 1];
    if (!last.isFinish) pushFail('末个里程碑未标记 isFinish');
    if (Math.abs(last.km - declKm) > 0.1 + 1e-9) pushFail(`末里程碑 ${last.km} ≠ distanceKm ${declKm}`);
  }

  const selfX = pts.length >= 3 ? countSelfIntersections(pts) : 0;
  return {
    id: route.id,
    name: route.name,
    pts: st.points,
    geometryKm: st.geometryKm,
    distanceKm: declKm,
    ratio: +ratio.toFixed(3),
    maxSegM: st.maxSegmentM,
    avgSegM: st.avgSegmentM,
    maxSlope: +maxSlope.toFixed(2),
    maxEleJumpM: Math.round(maxJump),
    selfIntersections: selfX,
    level: fails.length ? 'FAIL' : warns.length ? 'WARN' : 'PASS',
    fails,
    warns,
  };
}

async function main() {
  const all = JSON.parse(fs.readFileSync(ROUTES_JSON, 'utf8'));
  const routes = ONLY ? all.filter((r) => ONLY.has(r.id)) : all;
  if (ONLY && !routes.length) { console.error('--only 未匹配到路线'); process.exitCode = 1; return; }
  const ids = new Set();
  const dupIds = [];
  for (const r of all) { if (ids.has(r.id)) dupIds.push(r.id); ids.add(r.id); }
  const covIndex = buildCoverageIndex(all);
  const results = [];
  for (const r of routes) {
    const res = checkRoute(r);
    if (dupIds.includes(r.id)) { res.fails.push('id 重复'); res.level = 'FAIL'; }
    const overlap = overlapRatio(r, covIndex);
    res.overlap = +overlap.toFixed(2);
    if (overlap > 0.3) {
      res.warns.push(`与其它路线重合 ${(overlap * 100).toFixed(0)}% > 30%`);
      if (res.level === 'PASS') res.level = 'WARN';
    }
    results.push(res);
  }
  console.log('\n=== route-quality（离线几何门禁）===');
  console.table(results.map((r) => ({
    id: r.id,
    pts: r.pts,
    geoKm: r.geometryKm,
    declKm: r.distanceKm,
    ratio: r.ratio,
    maxSegM: r.maxSegM,
    selfX: r.selfIntersections,
    overlap: `${Math.round(r.overlap * 100)}%`,
    level: r.level,
    issues: [...r.fails, ...r.warns].slice(0, 2).join('；'),
  })));
  const fails = results.filter((r) => r.level === 'FAIL');
  const warns = results.filter((r) => r.level === 'WARN');
  const totalPoints = results.reduce((s, r) => s + r.pts, 0);
  console.log(`\n合计 ${results.length} 条、${totalPoints} 点：PASS ${results.length - fails.length - warns.length} / WARN ${warns.length} / FAIL ${fails.length}`);
  if (totalPoints > 60000) {
    console.log(`[FAIL] 全库点数 ${totalPoints} > 60000`);
    process.exitCode = 1;
  }
  if (fails.length) {
    console.log('\n[FAIL]');
    for (const r of fails) for (const m of r.fails) console.log(`  - ${r.id}: ${m}`);
  }
  if (warns.length) {
    console.log('\n[WARN]');
    for (const r of warns) for (const m of r.warns) console.log(`  - ${r.id}: ${m}`);
  }
  if (JSON_OUT) {
    const outFile = path.join(ROOT, 'tools/.cache/route-quality-report.json');
    fs.mkdirSync(path.dirname(outFile), { recursive: true });
    fs.writeFileSync(outFile, JSON.stringify({ generatedAt: new Date().toISOString(), routes: results.length, fails: fails.length, warns: warns.length, results }, null, 2));
    console.log(`报告：${path.relative(ROOT, outFile)}`);
  }
  process.exitCode = fails.length ? 1 : 0;
}

main().catch((e) => { console.error(e); process.exit(1); });
