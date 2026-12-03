#!/usr/bin/env node
// 专用：Camino Francés 780km 无法单次 BRouter，分段拼接生成。
import fs from 'node:fs';
import path from 'node:path';
import { ROUTES } from './new-routes-data.mjs';

const OUT = path.join(process.cwd(), 'tools/.cache/new-routes');
const def = ROUTES.find((r) => r.id === 'camino-frances');
const bias = def.bias;
const R = 6371000, rad = (d) => (d * Math.PI) / 180;
const hav = (a, b) => { const dLat = rad(b.lat - a.lat), dLng = rad(b.lng - a.lng); const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2; return 2 * R * Math.asin(Math.min(1, Math.sqrt(h))); };
const lenKm = (pts) => { let t = 0; for (let i = 1; i < pts.length; i++) t += hav(pts[i - 1], pts[i]); return t / 1000; };
function fetchTO(url, opts, ms) { const c = new AbortController(); const id = setTimeout(() => c.abort(), ms); return fetch(url, { ...opts, signal: c.signal }).finally(() => clearTimeout(id)); }
async function photon(q) { try { const r = await fetchTO('https://photon.komoot.io/api/?q=' + encodeURIComponent(q) + '&limit=1&lat=' + bias.lat + '&lon=' + bias.lng, {}, 15000); const j = await r.json(); const f = j.features && j.features[0]; return f ? { q, lat: f.geometry.coordinates[1], lng: f.geometry.coordinates[0] } : null; } catch { return null; } }
async function brouter(pts) { const lonlats = pts.map((p) => p.lng.toFixed(6) + ',' + p.lat.toFixed(6)).join('%7C'); for (let a = 1; a <= 4; a++) { try { const r = await fetchTO('https://brouter.de/brouter?lonlats=' + lonlats + '&profile=trekking&alternativeidx=0&format=geojson', {}, 60000); const txt = await r.text(); let j; try { j = JSON.parse(txt); } catch { console.log('  seg non-json', pts.map(p=>p.q).join('-')); await new Promise(x=>setTimeout(x,3000*a)); continue; } const f = j.features[0]; return { coords: f.geometry.coordinates.map((c) => ({ lat: c[1], lng: c[0], ele: Math.round(c[2] || 0) })), ascend: Math.round(Number(f.properties['filtered ascend']) || 0) }; } catch (e) { console.log('  seg err', e.message); await new Promise(x=>setTimeout(x,3000*a)); } } throw new Error('seg failed'); }

const anchorNames = ['Saint-Jean-Pied-de-Port', 'Pamplona', 'Logrono', 'Burgos', 'Leon', 'Astorga', 'Santiago de Compostela'];
const pts = [];
for (const q of anchorNames) { const p = await photon(q); if (p) { pts.push(p); console.log('anchor', q, '->', p.lat.toFixed(4), p.lng.toFixed(4)); } else console.log('MISS', q); await new Promise(r=>setTimeout(r,400)); }
let coords = [], ascend = 0;
for (let i = 1; i < pts.length; i++) {
  const seg = await brouter([pts[i - 1], pts[i]]);
  console.log('  seg', pts[i-1].q, '->', pts[i].q, 'km', (lenKm(seg.coords)).toFixed(1), 'asc', seg.ascend);
  let s = seg.coords;
  if (coords.length && hav(coords[coords.length - 1], s[0]) < 1) s = s.slice(1);
  coords = coords.concat(s);
  ascend += seg.ascend;
  await new Promise(r=>setTimeout(r,800));
}
const km = Number(lenKm(coords).toFixed(1));
// 里程碑投影
function kmAlong(pts, t) { let acc = 0, best = { d: Infinity, km: 0 }; const kx = Math.cos(rad(t.lat)) * 111320, ky = 110540; for (let i = 1; i < pts.length; i++) { const a = pts[i - 1], b = pts[i]; const seg = hav(a, b); const px = (t.lng - a.lng) * kx, py = (t.lat - a.lat) * ky, bx = (b.lng - a.lng) * kx, by = (b.lat - a.lat) * ky; const l2 = bx * bx + by * by; let u = l2 ? (px * bx + py * by) / l2 : 0; u = Math.max(0, Math.min(1, u)); const d = Math.hypot(px - bx * u, py - by * u); if (d < best.d) best = { d, km: (acc + seg * u) / 1000 }; acc += seg; } return best.km; }
const ms = [];
for (const m of def.milestones) {
  let kmv;
  if (m.isFinish) kmv = km;
  else { const p = await photon(m.q); kmv = p ? Number(kmAlong(coords, p).toFixed(1)) : 0; }
  ms.push({ name: m.name, km: kmv, icon: m.icon, note: m.note, ...(m.isFinish ? { isFinish: true } : {}) });
  await new Promise(r=>setTimeout(r,300));
}
const route = {
  id: def.id, ...def.meta,
  disclaimer: '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。',
  priceType: 'free',
  distanceKm: km, elevationGainM: ascend,
  coverImage: 'assets/images/route_cover_' + def.id + '.jpg',
  distanceSource: 'brouter-segmented',
  coordinates: coords, milestones: ms,
};
fs.writeFileSync(path.join(OUT, 'camino-frances.json'), JSON.stringify(route, null, 2));
console.log('SAVED camino-frances km', km, 'ascend', ascend, 'pts', coords.length);
console.log(JSON.stringify(ms));