#!/usr/bin/env node
/**
 * 路线数据自检（离线，不依赖网络）。
 * - 结构性错误会让进程以非 0 退出：坐标缺失、坐标越界、里程碑不单调、首尾不符
 * - 几何长度与声明距离的偏差只报警告：未修正的示意路线会命中，属于已知问题
 *
 * 用法：node tools/check_routes.mjs
 */
import { ROUTES } from '../src/data/routes.ts';

const R = 6371000;
const rad = (d) => (d * Math.PI) / 180;
const hv = (a, b) => {
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
};

const KNOWN_UNVERIFIED = new Set(['wugongshan-classic', 'gedisi-canyon', 'yubeng-trek', 'kula-kangri']);
const errors = [];
const warnings = [];
const rows = [];

const ids = new Set();
for (const route of ROUTES) {
  if (ids.has(route.id)) errors.push(`${route.id}: duplicate id`);
  ids.add(route.id);

  const pts = route.coordinates ?? [];
  if (pts.length < 2) {
    errors.push(`${route.id}: needs >= 2 coordinates, got ${pts.length}`);
    continue;
  }
  for (const p of pts) {
    if (!(p.lat >= -90 && p.lat <= 90) || !(p.lng >= -180 && p.lng <= 180)) {
      errors.push(`${route.id}: coordinate out of range (${p.lat}, ${p.lng})`);
      break;
    }
    if (!Number.isFinite(p.ele)) {
      errors.push(`${route.id}: non-numeric ele`);
      break;
    }
  }

  let geoM = 0;
  let minSeg = Infinity;
  for (let i = 1; i < pts.length; i++) {
    const d = hv(pts[i - 1], pts[i]);
    geoM += d;
    if (d < minSeg) minSeg = d;
  }
  if (minSeg < 3) warnings.push(`${route.id}: duplicated/near-duplicate points (min segment ${minSeg.toFixed(1)}m)`);
  if (!(route.distanceKm > 0)) errors.push(`${route.id}: distanceKm must be > 0`);
  if (!(route.elevationGainM > 0)) errors.push(`${route.id}: elevationGainM must be > 0`);

  const ms = route.milestones ?? [];
  if (!ms.length) errors.push(`${route.id}: no milestones`);
  else {
    if (ms[0].km !== 0) errors.push(`${route.id}: first milestone km must be 0`);
    for (let i = 1; i < ms.length; i++) {
      if (!(ms[i].km > ms[i - 1].km)) errors.push(`${route.id}: milestone km not increasing at #${i}`);
    }
    const last = ms[ms.length - 1];
    if (!last.isFinish) warnings.push(`${route.id}: last milestone is not marked isFinish`);
    if (Math.abs(last.km - route.distanceKm) > 0.15) {
      errors.push(`${route.id}: last milestone ${last.km} != distanceKm ${route.distanceKm}`);
    }
  }

  const ratio = geoM / 1000 / route.distanceKm;
  const flag = KNOWN_UNVERIFIED.has(route.id) ? 'KNOWN-UNVERIFIED' : 'OK';
  if (ratio < 0.85 || ratio > 1.18) {
    if (!KNOWN_UNVERIFIED.has(route.id)) {
      warnings.push(`${route.id}: geometry ${(geoM / 1000).toFixed(1)}km vs declared ${route.distanceKm}km (ratio ${ratio.toFixed(2)})`);
    }
  }
  rows.push({
    id: route.id,
    points: pts.length,
    geoKm: +(geoM / 1000).toFixed(1),
    declaredKm: route.distanceKm,
    ratio: +ratio.toFixed(2),
    gain: route.elevationGainM,
    status: flag,
  });
}

console.table(rows);

if (warnings.length) {
  console.log('\nWARNINGS:');
  for (const w of warnings) console.log(`  - ${w}`);
}
if (errors.length) {
  console.error('\nERRORS:');
  for (const e of errors) console.error(`  - ${e}`);
  console.error(`\ncheck_routes: FAILED (${errors.length} errors)`);
  process.exit(1);
}
console.log(`\ncheck_routes: OK (${ROUTES.length} routes, ${warnings.length} warnings)`);