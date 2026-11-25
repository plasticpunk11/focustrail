#!/usr/bin/env node
/**
 * 把 tools/.cache/rebuild/result/*.json 写回两份路线数据源。
 * 只改动 coordinates / distanceKm / elevationGainM / milestones[].km。
 */
import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const TS = path.join(ROOT, 'src/data/routes.ts');
const JSONF = path.join(ROOT, 'focustrail_flutter/assets/data/routes.json');
const RES = path.join(ROOT, 'tools/.cache/rebuild/result');
const BAK = path.join(ROOT, 'tools/.cache/backup');
fs.mkdirSync(BAK, { recursive: true });

const stamp = new Date().toISOString().replace(/[:.]/g, '-');
for (const f of [TS, JSONF]) {
  const b = path.join(BAK, `${path.basename(f)}.${stamp}.bak`);
  fs.copyFileSync(f, b);
  console.log('backup ->', path.relative(ROOT, b));
}

const results = fs
  .readdirSync(RES)
  .filter((f) => f.endsWith('.json'))
  .map((f) => JSON.parse(fs.readFileSync(path.join(RES, f), 'utf8')));

/* ---------- routes.json ---------- */
const data = JSON.parse(fs.readFileSync(JSONF, 'utf8'));
for (const r of results) {
  const route = data.find((x) => x.id === r.id);
  if (!route) throw new Error('missing ' + r.id);
  route.coordinates = r.points.map((p) => ({ lat: p.lat, lng: p.lng, ele: p.ele }));
  route.distanceKm = r.distanceKm;
  route.elevationGainM = r.elevationGainM;
  route.milestones = route.milestones.map((m, i) => ({ ...m, km: r.milestones[i].km }));
}
fs.writeFileSync(JSONF, JSON.stringify(data, null, 2) + '\n');

/* ---------- routes.ts ---------- */
let ts = fs.readFileSync(TS, 'utf8');
const parts = ts.split(/\n  \{\n/);

function fmtCoord(p) {
  return `      { lat: ${p.lat}, lng: ${p.lng}, ele: ${p.ele} },`;
}

for (const r of results) {
  const idx = parts.findIndex((blk) => blk.includes(`    id: '${r.id}',`));
  if (idx < 0) throw new Error('block not found: ' + r.id);
  let blk = parts[idx];

  const coords = '    coordinates: [\n' + r.points.map(fmtCoord).join('\n') + '\n    ],';
  blk = blk.replace(/    coordinates: \[[\s\S]*?\n    \],/, coords);
  blk = blk.replace(/    distanceKm: [\d.]+,/, `    distanceKm: ${r.distanceKm},`);
  blk = blk.replace(/    elevationGainM: [\d.]+,/, `    elevationGainM: ${r.elevationGainM},`);

  const msStart = blk.indexOf('    milestones: [');
  const msEnd = blk.indexOf('\n    ],', msStart);
  if (msStart > 0 && msEnd > msStart) {
    const seg = blk.slice(msStart, msEnd);
    const lines = seg.split('\n');
    let k = 0;
    for (let i = 0; i < lines.length; i++) {
      if (/\{ name:/.test(lines[i]) && k < r.milestones.length) {
        lines[i] = lines[i].replace(/km: [\d.]+/, `km: ${r.milestones[k].km.toFixed(1)}`);
        k++;
      }
    }
    blk = blk.slice(0, msStart) + lines.join('\n') + blk.slice(msEnd);
  }
  parts[idx] = blk;
}
ts = parts.join('\n  {\n');
fs.writeFileSync(TS, ts);

console.log('\n更新字段汇总:');
for (const r of results) {
  console.log(`  ${r.id}: ${r.meta.oldKm}->${r.distanceKm} km, gain ${r.meta.oldGain}->${r.elevationGainM}, pts ${r.meta.oldPoints}->${r.points.length}`);
}