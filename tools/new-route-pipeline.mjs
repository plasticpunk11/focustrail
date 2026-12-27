#!/usr/bin/env node
/**
 * [历史脚本，B1 起由 route-ingest.mjs 取代]
 * 新路线样例流水线：relation 几何优先 → Open-Elevation 补海拔 → 里程/爬升 → 里程碑投影 km。
 * 仅输出草案到 tools/.cache/new-routes/<id>.json，不写 routes.json。
 * 用法：node tools/new-route-pipeline.mjs
 */
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { ROUTES } from './new-routes-data.mjs';

const ROOT = process.cwd();
const OUT = path.join(ROOT, 'tools/.cache/new-routes');
fs.mkdirSync(OUT, { recursive: true });

const R = 6371000;
const rad = (d) => (d * Math.PI) / 180;
const hav = (a, b) => {
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
};
const lenKm = (pts) => {
  let t = 0;
  for (let i = 1; i < pts.length; i++) t += hav(pts[i - 1], pts[i]);
  return t / 1000;
};
function fetchTO(url, opts, ms) {
  const c = new AbortController();
  const id = setTimeout(() => c.abort(), ms);
  return fetch(url, { ...opts, signal: c.signal }).finally(() => clearTimeout(id));
}

const OPCACHE = path.join(OUT, '_overpass');
fs.mkdirSync(OPCACHE, { recursive: true });
async function overpass(ql, ms = 70000) {
  const key = crypto.createHash('sha1').update(ql).digest('hex').slice(0, 16);
  const cf = path.join(OPCACHE, key + '.json');
  if (fs.existsSync(cf)) { try { return JSON.parse(fs.readFileSync(cf, 'utf8')); } catch {} }
  const mirrors = [
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
    'https://overpass-api.de/api/interpreter',
  ];
  for (let attempt = 1; attempt <= 3; attempt++) {
    for (const m of mirrors) {
      try {
        const r = await fetchTO(m, {
          method: 'POST',
          headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
          body: 'data=' + encodeURIComponent(ql),
        }, ms);
        if (!r.ok) { console.log('   overpass', m, 'HTTP', r.status); continue; }
        const txt = await r.text();
        let j;
        try { j = JSON.parse(txt); } catch { console.log('   overpass', m, 'bad json'); continue; }
        fs.writeFileSync(cf, JSON.stringify(j));
        return j;
      } catch (e) { console.log('   overpass', m, 'ERR', e.message); }
    }
    await new Promise((r) => setTimeout(r, 1500 * attempt));
  }
  return null;
}

function stitchRel(rel) {
  const ways = (rel.members || []).filter((m) => m.type === 'way' && Array.isArray(m.geometry) && m.geometry.length);
  let line = [];
  for (const w of ways) {
    let geom = w.geometry.map((p) => ({ lat: p.lat, lng: p.lon }));
    if (line.length) {
      const last = line[line.length - 1];
      const d0 = hav(last, geom[0]);
      const d1 = hav(last, geom[geom.length - 1]);
      if (d1 < d0) geom = geom.reverse();
      if (hav(last, geom[0]) < 1) geom = geom.slice(1);
    }
    line = line.concat(geom);
  }
  return line;
}

function dp(points, tol) {
  if (points.length < 3) return points;
  const kx = Math.cos(rad(points[0].lat)) * 111320;
  const ky = 110540;
  const keep = new Uint8Array(points.length);
  keep[0] = 1; keep[points.length - 1] = 1;
  const st = [[0, points.length - 1]];
  const perp = (p, a, b) => {
    const px = (p.lng - a.lng) * kx, py = (p.lat - a.lat) * ky;
    const bx = (b.lng - a.lng) * kx, by = (b.lat - a.lat) * ky;
    const l2 = bx * bx + by * by;
    let t = l2 ? (px * bx + py * by) / l2 : 0;
    t = Math.max(0, Math.min(1, t));
    return Math.hypot(px - bx * t, py - by * t);
  };
  while (st.length) {
    const [a, b] = st.pop();
    let mx = 0, idx = -1;
    for (let i = a + 1; i < b; i++) {
      const d = perp(points[i], points[a], points[b]);
      if (d > mx) { mx = d; idx = i; }
    }
    if (idx > 0 && mx > tol) { keep[idx] = 1; st.push([a, idx], [idx, b]); }
  }
  return points.filter((_, i) => keep[i]);
}

async function elevate(pts) {
  const out = [];
  for (let i = 0; i < pts.length; i += 100) {
    const batch = pts.slice(i, i + 100);
    const locs = batch.map((p) => p.lat + ',' + p.lng).join('|');
    let ok = false;
    for (let attempt = 1; attempt <= 4 && !ok; attempt++) {
      try {
        const r = await fetchTO('https://api.opentopodata.org/v1/srtm90m?locations=' + encodeURIComponent(locs), {}, 25000);
        if (!r.ok) throw new Error('HTTP ' + r.status);
        const j = await r.json();
        const res = j.results || [];
        batch.forEach((p, k) => out.push({ lat: p.lat, lng: p.lng, ele: res[k] && res[k].elevation != null ? Math.round(res[k].elevation) : 0 }));
        ok = true;
      } catch (e) {
        console.log('   elev fail(opentopodata attempt ' + attempt + ')', e.message);
        if (attempt < 4) await new Promise((r) => setTimeout(r, 2000 * attempt));
      }
    }
    if (!ok) batch.forEach((p) => out.push({ lat: p.lat, lng: p.lng, ele: 0 }));
    await new Promise((r) => setTimeout(r, 1100));
  }
  return out;
}

function ascendM(pts) {
  if (pts.length < 3) return 0;
  const ele = pts.map((p) => p.ele);
  const w = 2;
  const sm = ele.map((_, i) => {
    let s = 0, n = 0;
    for (let j = Math.max(0, i - w); j <= Math.min(ele.length - 1, i + w); j++) { s += ele[j]; n++; }
    return s / n;
  });
  let a = 0;
  for (let i = 1; i < sm.length; i++) { const d = sm[i] - sm[i - 1]; if (d > 1) a += d; }
  return Math.round(a);
}

async function photon(q, bias) {
  try {
    const r = await fetchTO('https://photon.komoot.io/api/?q=' + encodeURIComponent(q) + '&limit=1&lat=' + bias.lat + '&lon=' + bias.lng, {}, 15000);
    const j = await r.json();
    const f = j.features && j.features[0];
    if (!f) return null;
    return { lat: f.geometry.coordinates[1], lng: f.geometry.coordinates[0], name: (f.properties && f.properties.name) || q };
  } catch { return null; }
}

function kmAlong(pts, t) {
  let acc = 0, best = { d: Infinity, km: 0 };
  const kx = Math.cos(rad(t.lat)) * 111320, ky = 110540;
  for (let i = 1; i < pts.length; i++) {
    const a = pts[i - 1], b = pts[i];
    const seg = hav(a, b);
    const px = (t.lng - a.lng) * kx, py = (t.lat - a.lat) * ky;
    const bx = (b.lng - a.lng) * kx, by = (b.lat - a.lat) * ky;
    const l2 = bx * bx + by * by;
    let u = l2 ? (px * bx + py * by) / l2 : 0;
    u = Math.max(0, Math.min(1, u));
    const d = Math.hypot(px - bx * u, py - by * u);
    if (d < best.d) best = { d, km: (acc + seg * u) / 1000 };
    acc += seg;
  }
  return best.km;
}

async function brouter(pts) {
  const lonlats = pts.map((p) => p.lng.toFixed(6) + ',' + p.lat.toFixed(6)).join('%7C');
  let j = null;
  for (let attempt = 1; attempt <= 4 && !j; attempt++) {
    try {
      const r = await fetchTO('https://brouter.de/brouter?lonlats=' + lonlats + '&profile=trekking&alternativeidx=0&format=geojson', {}, 60000);
      const txt = await r.text();
      try { j = JSON.parse(txt); } catch { console.log('   brouter non-json(attempt ' + attempt + ')'); if (attempt < 4) await new Promise((x) => setTimeout(x, 3000 * attempt)); }
    } catch (e) { console.log('   brouter err(attempt ' + attempt + ')', e.message); if (attempt < 4) await new Promise((x) => setTimeout(x, 3000 * attempt)); }
  }
  if (!j || !j.features || !j.features[0]) throw new Error('BRouter failed');
  const f = j.features[0];
  return {
    coords: f.geometry.coordinates.map((c) => ({ lat: c[1], lng: c[0], ele: Math.round(c[2] || 0) })),
    km: Number(f.properties['track-length']) / 1000,
    ascend: Math.round(Number(f.properties['filtered ascend']) || 0),
  };
}

const LEGACY_ROUTES = [ // superseded by new-routes-data.mjs
  {
    id: 'kumano-nakahechi',
    meta: {
      name: '熊野古道中边路', englishName: 'Kumano Kodo Nakahechi',
      region: '日本·和歌山县', country: '日本', mountainRange: '纪伊山地',
      themes: ['古道', '朝圣', '森林'], difficulty: 3, daysSuggested: 3, priceType: 'free',
      intro: '沿着千年朝圣者的足迹，从滝尻王子拾级而上，穿过杉木林与雾中山道，最终抵达熊野本宫大社。石板路、王子社与原始森林交织，每一步都通向神域。',
      bestSeason: '春、秋较舒适；雨季与台风季需检查步道状况',
      disclaimer: '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。',
      distanceNote: '文档口径：中边路主线约37.8km（精华段约7–7.5km）；本线取OSM中边路主relation几何',
      souvenir: { id: 'souvenir-kumano', name: '熊野三山御守', subtitle: '中边路 · 本宫大社', story: '千年朝圣道上的一枚御守，见证你一步步走向熊野神域。', symbol: 'lantern' },
    },
    bias: { lat: 33.85, lng: 135.75 },
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"="熊野古道 中辺路"];out geom;',
    match: (rel) => rel.tags && rel.tags.name === '熊野古道 中辺路',
    tol: 25,
    milestones: [
      { q: '滝尻王子', name: '滝尻王子', icon: 'start', note: '中边路起点，石阶与杉木林相伴出发' },
      { q: 'Takahara', name: '高原', icon: 'village', note: '山间小村与王子社，远眺群峰' },
      { q: '継桜王子', name: '継桜王子', icon: 'pass', note: '古杉环绕的王子社，中边路中点' },
      { q: '発心門王子', name: '発心門王子', icon: 'pass', note: '熊野本宫大社的入口之门' },
      { q: '熊野本宮大社', name: '熊野本宮大社', icon: 'peak', note: '熊野三山之一，朝圣终点', isFinish: true },
    ],
  },
  {
    id: 'laugavegur',
    meta: {
      name: '冰岛劳加维格徒步', englishName: 'Laugavegur Trail',
      region: '冰岛·高地', country: '冰岛', mountainRange: '冰岛中央高地',
      themes: ['火山', '彩色流纹岩', '黑沙荒原'], difficulty: 4, daysSuggested: 4, priceType: 'free',
      intro: '从兰德曼纳劳卡的五彩流纹岩山脊出发，穿越地热蒸汽、黑曜石与冰川河，最后走进Þórsmörk的桦树林。色彩从暖到冷再到绿，是冰岛高地最丰富的一段。',
      bestSeason: '6月下旬至9月中旬（依雪况与高地道路开放）',
      disclaimer: '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。',
      distanceNote: '文档口径：约54–55km单程；本线取OSM Laugavegur relation几何',
      souvenir: { id: 'souvenir-laugavegur', name: '高地火山岩徽章', subtitle: '彩色流纹岩 · 冰岛', story: '从彩色山脊到黑沙荒原，这枚徽章封存了冰岛高地最浓烈的色彩。', symbol: 'ridge' },
    },
    bias: { lat: 63.85, lng: -19.2 },
    force: 'brouter',
    overpass: '[out:json][timeout:90];relation["route"~"hiking|foot"]["name"~"Laugavegur",i](63.55,-19.7,64.1,-18.6);out geom;',
    match: (rel) => rel.tags && /Laugavegur/i.test(rel.tags.name || ''),
    tol: 25,
    milestones: [
      { q: 'Landmannalaugar', name: '兰德曼纳劳卡', icon: 'start', note: '彩色流纹岩山脊的起点' },
      { q: 'Hrafntinnusker', name: '黑曜石营地', icon: 'camp', note: '高地第一夜，黑曜石与冰川荒原' },
      { q: 'Álftavatn', name: '天鹅湖', icon: 'camp', note: '湖畔营地，色彩转为冷调' },
      { q: 'Emstrur', name: '恩斯特勒', icon: 'camp', note: '黑沙荒原边缘的绿洲营地' },
      { q: 'Þórsmörk', name: '索斯莫克', icon: 'peak', note: '桦树林与冰川山谷的终点', isFinish: true },
    ],
  },
  {
    id: 'south-kaibab',
    meta: {
      name: '大峡谷南凯巴布步道', englishName: 'South Kaibab Trail',
      region: '美国·亚利桑那州', country: '美国', mountainRange: '大峡谷',
      themes: ['峡谷', '红岩层', '观景脊线'], difficulty: 4, daysSuggested: 1, priceType: 'free',
      intro: '从南缘沿陡峭的之字形步道一路下切，越过Ooh Aah Point直抵Cedar Ridge，把巨大的红色岩层剖面一层层展开在眼前。下行轻快，回程才是真正的考验。',
      bestSeason: '春秋较适合；夏季高温、冬季冰雪',
      disclaimer: '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。',
      distanceNote: '文档口径：至Cedar Ridge约4.8km往返（单程约2.4km）；本线取单程Ooh Aah→Cedar Ridge段轨迹',
      souvenir: { id: 'souvenir-kaibab', name: '大峡谷红岩徽章', subtitle: 'Cedar Ridge · 峡谷', story: '一层层红色岩壁在脚下展开，这枚徽章记住了你深入峡谷又爬回边缘的专注。', symbol: 'stone' },
    },
    bias: { lat: 36.05, lng: -112.08 },
    force: 'brouter',
    overpass: '[out:json][timeout:60];relation["route"~"hiking|foot"]["name"~"South Kaibab",i](36.02,-112.13,36.09,-112.04);out geom;',
    match: (rel) => rel.tags && /South Kaibab/i.test(rel.tags.name || ''),
    tol: 10,
    milestones: [
      { q: 'South Kaibab Trailhead', name: '南凯巴布登山口', icon: 'start', note: '从南缘步道口开始下切' },
      { q: 'Ooh Aah Point', name: 'Ooh Aah Point', icon: 'pass', note: '第一个观景平台，峡谷豁然展开' },
      { q: 'Cedar Ridge', name: '雪松岭', icon: 'peak', note: '本次折返点，红色岩层尽收眼底', isFinish: true },
    ],
  },
];

async function process_(def) {
  console.log('\n==== ' + def.id + ' (' + def.meta.name + ') ====');
  let coords = null, source = null, officialTagKm = null, brouterAscend = null;

  if (def.overpass && def.force !== 'brouter') {
    const j = await overpass(def.overpass);
    if (j && j.elements) {
      const re = def.matchRe ? new RegExp(def.matchRe, 'i') : null;
      const cands = j.elements.filter((e) => e.type === 'relation' && re && re.test((e.tags && e.tags.name) || ''));
      console.log('   relation hits:', cands.length, cands.map((c) => c.tags.name + '#' + c.id).join(' | '));
      let best = null, bestKm = -1;
      for (const rel of cands) {
        const line = stitchRel(rel);
        const km = lenKm(line);
        if (km > bestKm) { bestKm = km; best = line; }
        if (rel.tags.distance) officialTagKm = rel.tags.distance;
      }
      if (best && best.length > 10) coords = best, source = 'relation';
    }
  }

  if (!coords && def.relationIds && def.relationIds.length) {
    const ql = '[out:json][timeout:150];rel(id:' + def.relationIds.join(',') + ');out geom;';
    const j = await overpass(ql);
    if (j && j.elements) {
      const byId = {}; j.elements.forEach((e) => (byId[e.id] = e));
      let line = [];
      for (const id of def.relationIds) {
        const rel = byId[id]; if (!rel) continue;
        let seg = stitchRel(rel); if (seg.length < 2) continue;
        if (line.length) {
          const last = line[line.length - 1];
          const d0 = hav(last, seg[0]), d1 = hav(last, seg[seg.length - 1]);
          if (d1 < d0) seg.reverse();
          if (hav(last, seg[0]) < 1) seg = seg.slice(1);
        }
        line = line.concat(seg);
      }
      if (line.length > 10) { coords = line; source = 'relation'; console.log('   relationIds stitched km', lenKm(line).toFixed(1)); }
    }
  }

  if (!coords) {
    console.log('   no usable relation -> BRouter fallback');
    const anchorQs = def.anchors || def.milestones.map((m) => m.q);
    const anchors = [];
    for (const q of anchorQs) {
      const p = await photon(q, def.bias);
      if (p) anchors.push(p), console.log('   anchor', q, '->', p.lat.toFixed(5) + ',' + p.lng.toFixed(5));
      else console.log('   anchor', q, 'MISS');
      await new Promise((r) => setTimeout(r, 400));
    }
    if (anchors.length < 2) { console.log('   FAIL: anchors<2'); return null; }
    const br = await brouter(anchors);
    coords = br.coords; source = 'brouter'; brouterAscend = br.ascend;
    console.log('   BRouter km', br.km.toFixed(1), 'ascend', br.ascend);
  }

  const simplified = dp(coords, def.tol);
  console.log('   simplified points:', simplified.length, '(from', coords.length + ')');
  const withEle = source === 'brouter' ? simplified : await elevate(simplified);
  const km = Number(lenKm(withEle).toFixed(1));
  const ascend = source === 'brouter' && brouterAscend != null ? brouterAscend : ascendM(withEle);
  console.log('   final km', km, 'ascend', ascend, 'officialTagKm', officialTagKm);

  // milestones
  const ms = [];
  for (let i = 0; i < def.milestones.length; i++) {
    const m = def.milestones[i];
    let kmv;
    if (m.isFinish) kmv = km;
    else {
      const p = await photon(m.q, def.bias);
      kmv = p ? Number(kmAlong(withEle, p).toFixed(1)) : Number(((i / (def.milestones.length - 1)) * km).toFixed(1));
      await new Promise((r) => setTimeout(r, 300));
    }
    kmv = Math.max(0, Math.min(km, kmv));
    ms.push({ name: m.name, km: kmv, icon: m.icon, note: m.note, ...(m.isFinish ? { isFinish: true } : {}) });
  }
  // enforce monotonic
  for (let i = 1; i < ms.length; i++) if (ms[i].km < ms[i - 1].km) ms[i].km = ms[i - 1].km;

  const route = {
    id: def.id,
    ...def.meta,
    disclaimer: def.meta.disclaimer || '数据仅供参考，真实徒步请以专业轨迹与实地气象为准。',
    priceType: def.meta.priceType || 'free',
    distanceKm: km,
    elevationGainM: ascend,
    coverImage: 'assets/images/route_cover_' + def.id + '.jpg',
    distanceSource: source,
    coordinates: withEle,
    milestones: ms,
  };
  fs.writeFileSync(path.join(OUT, def.id + '.json'), JSON.stringify(route, null, 2));
  console.log('   SAVED', def.id + '.json', '| km', km, '| gain', ascend, '| pts', withEle.length, '| src', source);
  return { id: def.id, km, ascend, pts: withEle.length, source, officialTagKm };
}

const onlyArg = process.argv.find((a) => a.startsWith('--only='));
const ONLY = onlyArg ? new Set(onlyArg.slice(7).split(',').map((s) => s.trim())) : null;
const summary = [];
for (const def of ROUTES) {
  if (ONLY && !ONLY.has(def.id)) continue;
  try { const r = await process_(def); if (r) summary.push(r); }
  catch (e) { console.log('   ERROR', def.id, e.message); }
}
console.log('\n===== SUMMARY =====');
console.table(summary);