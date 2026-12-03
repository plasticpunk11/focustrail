#!/usr/bin/env node
// 把 30 条文档路线草案写入 Flutter 单一真源 routes.json：
// 移除 4 条重叠旧 id，保留 6 条原有独有路线，追加 30 条文档路线（fuji/everest/tmb 复用同 id，camino 用新 id）。
import fs from 'node:fs';
import path from 'node:path';
import { ROUTES } from './new-routes-data.mjs';

const JSONF = 'focustrail_flutter/assets/data/routes.json';
const DIR = 'tools/.cache/new-routes';
const OVERLAP = new Set(['fuji-yoshida', 'everest-ebc', 'tour-du-mont-blanc', 'camino-sarria']);
const APPROX = new Set(['inca-trail', 'fitz-roy', 'santa-cruz-trek', 'kilimanjaro-machame', 'larapinta-trail', 'camino-frances']);

const existing = JSON.parse(fs.readFileSync(JSONF, 'utf8'));
const kept = existing.filter((r) => !OVERLAP.has(r.id));
const docs = ROUTES.map((def) => {
  const r = JSON.parse(fs.readFileSync(path.join(DIR, def.id + '.json'), 'utf8'));
  if (APPROX.has(def.id)) {
    if (def.id === 'camino-frances') r.distanceNote = '【近似·待补全】仅覆盖 Camino 西班牙部分段约' + r.distanceKm + 'km，全线约765–780km，轨迹与距离待补全。';
    else r.distanceNote = '【近似·待精修】' + r.distanceNote;
  }
  // 里程碑规整：首=0、末=distanceKm 且 isFinish、保持递增（满足 route-check L1）
  if (r.milestones && r.milestones.length) {
    r.milestones[0].km = 0;
    for (let i = 1; i < r.milestones.length; i++) if (r.milestones[i].km < r.milestones[i - 1].km) r.milestones[i].km = r.milestones[i - 1].km;
    const last = r.milestones[r.milestones.length - 1];
    last.isFinish = true;
    last.km = r.distanceKm;
  }
  return r;
});

const out = [...kept, ...docs];
const ids = out.map((r) => r.id);
const dup = ids.filter((x, i) => ids.indexOf(x) !== i);
if (dup.length) throw new Error('重复 id: ' + [...new Set(dup)].join(','));

const bak = 'tools/.cache/backup';
fs.mkdirSync(bak, { recursive: true });
const stamp = new Date().toISOString().replace(/[:.]/g, '-');
fs.copyFileSync(JSONF, path.join(bak, 'routes.json.' + stamp + '.bak'));
fs.writeFileSync(JSONF, JSON.stringify(out, null, 2) + '\n');

console.log('written', out.length, 'routes = kept', kept.length, '+ docs', docs.length);
console.log('backup -> tools/.cache/backup/routes.json.' + stamp + '.bak');
console.log('\n--- 文档30条（新增/覆盖）---');
docs.forEach((r) => console.log(String(r.distanceKm).padStart(7), 'km |', r.id.padEnd(22), '|', (APPROX.has(r.id) ? '【近似】' : '  达标  '), '|', r.distanceNote.slice(0, 44)));
console.log('\n--- 保留原有 ---');
kept.forEach((r) => console.log(' ', r.id.padEnd(22), r.name));