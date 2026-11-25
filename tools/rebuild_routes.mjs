#!/usr/bin/env node
/**
 * 用 BRouter 真实步道轨迹重建 routes 坐标。
 * - 只处理真值可信的 6 条；OSM 无覆盖的 4 条保持不动
 * - DP 抽稀到目视贴合精度（默认 20m）
 * - distanceKm 取 BRouter 真实长度，elevationGainM 取 filtered ascend
 * - milestones km 按比例缩放，终点对齐新里程
 * 输出：tools/.cache/rebuild/<id>.json
 */
import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const BAK = path.join(ROOT, 'tools/.cache/backup');
const bakName = fs.readdirSync(BAK).filter((f) => f.startsWith('routes.json.')).sort()[0];
if (!bakName) throw new Error('缺少原始数据备份 tools/.cache/backup/routes.json.*.bak');
const ROUTES = JSON.parse(fs.readFileSync(path.join(BAK, bakName), 'utf8'));
const CACHE = path.join(ROOT, 'tools/.cache/rebuild');
const OUT = path.join(CACHE, 'result');
const TOL = Number(process.env.DP_TOL || 20);
fs.mkdirSync(OUT, { recursive: true });

const R = 6371000;
const rad = (d) => (d * Math.PI) / 180;

// 途经点调整：删除造成绕行/错误的锚点
const OVERRIDES = {
  'xiangshan-loop': { drop: [2] },
  'camino-sarria': { drop: [2] },
  'kailash-kora': { drop: [2] },
};

// 用官方节点约束，避免 BRouter 在朝圣路上绕行自行车道
const POINTS_OVERRIDE = {
  'camino-sarria': [
    { lat: 42.7783, lng: -7.4146 }, // Sarria
    { lat: 42.8078, lng: -7.6161 }, // Portomarin
    { lat: 42.8735, lng: -7.8685 }, // Palas de Rei
    { lat: 42.9142, lng: -8.0144 }, // Melide
    { lat: 42.928, lng: -8.1645 }, // Arzua
    { lat: 42.9305, lng: -8.361 }, // O Pedrouzo
    { lat: 42.8806, lng: -8.5447 }, // Santiago
  ],
};

const TARGETS = ['xiangshan-loop', 'fuji-yoshida', 'camino-sarria', 'kailash-kora', 'everest-ebc', 'tour-du-mont-blanc'];

// 里程碑地标坐标（朝圣之路原折线点分布不均，按比例缩放会失真，改用地理投影）
const LANDMARKS = {
  'camino-sarria': [
    { match: '萨里亚', lat: 42.7783, lng: -7.4146 },
    { match: '波尔托马林', lat: 42.8078, lng: -7.6161 },
    { match: '梅利德', lat: 42.9142, lng: -8.0144 },
    { match: '圣地亚哥', lat: 42.8806, lng: -8.5447 },
  ],
};

async function fetchTrack(points, id) {
  const file = path.join(CACHE, `${id}.json`);
  if (fs.existsSync(file)) return JSON.parse(fs.readFileSync(file, 'utf8')).json;
  const lonlats = points.map((p) => `${p.lng},${p.lat}`).join('%7C');
  const url = `https://brouter.de/brouter?lonlats=${lonlats}&profile=trekking&alternativeidx=0&format=geojson`;
  const res = await fetch(url);
  if (!res.ok) throw new Error(`BRouter ${res.status}`);
  const json = await res.json();
  fs.writeFileSync(file, JSON.stringify({ url, json }));
  await new Promise((r) => setTimeout(r, 800));
  return json;
}

function perpMeters(p, a, b, kx, ky) {
  const px = (p.lng - a.lng) * kx, py = (p.lat - a.lat) * ky;
  const bx = (b.lng - a.lng) * kx, by = (b.lat - a.lat) * ky;
  const len2 = bx * bx + by * by;
  let t = len2 ? (px * bx + py * by) / len2 : 0;
  t = Math.max(0, Math.min(1, t));
  return Math.hypot(px - bx * t, py - by * t);
}

function simplifyDp(points, tol) {
  if (points.length < 3) return points;
  const kx = Math.cos(rad(points[0].lat)) * 111320;
  const ky = 110540;
  const keep = new Uint8Array(points.length);
  keep[0] = 1;
  keep[points.length - 1] = 1;
  const stack = [[0, points.length - 1]];
  while (stack.length) {
    const [a, b] = stack.pop();
    let maxD = 0, idx = -1;
    for (let i = a + 1; i < b; i++) {
      const d = perpMeters(points[i], points[a], points[b], kx, ky);
      if (d > maxD) { maxD = d; idx = i; }
    }
    if (idx > 0 && maxD > tol) {
      keep[idx] = 1;
      stack.push([a, idx], [idx, b]);
    }
  }
  return points.filter((_, i) => keep[i]);
}

function simplifyLoop(points, tol) {
  const a = points[0];
  let far = 0, fd = 0;
  for (let i = 1; i < points.length; i++) {
    const d = Math.hypot(
      (points[i].lat - a.lat) * 110540,
      (points[i].lng - a.lng) * 111320 * Math.cos(rad(a.lat))
    );
    if (d > fd) { fd = d; far = i; }
  }
  if (fd < 500) return simplifyDp(points, tol);
  const s1 = simplifyDp(points.slice(0, far + 1), tol);
  const s2 = simplifyDp(points.slice(far), tol);
  return s1.concat(s2.slice(1));
}

function haversineM(a, b) {
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

/** 地标点到轨迹的垂足，返回该处的累计里程（km） */
function kmAlong(points, target) {
  let acc = 0;
  let best = { d: Infinity, km: 0 };
  const kx = Math.cos(rad(target.lat)) * 111320;
  const ky = 110540;
  for (let i = 1; i < points.length; i++) {
    const a = points[i - 1];
    const b = points[i];
    const seg = haversineM(a, b);
    const px = (target.lng - a.lng) * kx;
    const py = (target.lat - a.lat) * ky;
    const bx = (b.lng - a.lng) * kx;
    const by = (b.lat - a.lat) * ky;
    const len2 = bx * bx + by * by;
    let t = len2 ? (px * bx + py * by) / len2 : 0;
    t = Math.max(0, Math.min(1, t));
    const d = Math.hypot(px - bx * t, py - by * t);
    if (d < best.d) best = { d, km: (acc + seg * t) / 1000 };
    acc += seg;
  }
  return best.km;
}

function lengthKm(points) {
  let t = 0;
  for (let i = 1; i < points.length; i++) {
    const dLat = rad(points[i].lat - points[i - 1].lat);
    const dLng = rad(points[i].lng - points[i - 1].lng);
    const h =
      Math.sin(dLat / 2) ** 2 +
      Math.cos(rad(points[i - 1].lat)) * Math.cos(rad(points[i].lat)) * Math.sin(dLng / 2) ** 2;
    t += 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
  }
  return t / 1000;
}

const results = [];
for (const id of TARGETS) {
  const route = ROUTES.find((r) => r.id === id);
  const drop = OVERRIDES[id]?.drop || [];
  const pts =
    POINTS_OVERRIDE[id] ||
    route.coordinates.filter((_, i) => !drop.includes(i)).map((p) => ({ lat: p.lat, lng: p.lng }));
  const geo = await fetchTrack(pts, id);
  const f = geo.features[0];
  const coords = f.geometry.coordinates.map(([lng, lat, ele]) => ({ lat, lng, ele: Math.round(ele || 0) }));
  const simplified = simplifyLoop(coords, TOL);
  const realKm = Number((Number(f.properties['track-length']) / 1000).toFixed(1));
  const realAsc = Math.round(Number(f.properties['filtered ascend']) || 0);
  const oldKm = route.distanceKm;
  const lms = LANDMARKS[id] || [];
  const milestones = route.milestones.map((m) => {
    const lm = lms.find((l) => m.name.includes(l.match));
    let km = m.isFinish ? realKm : Number(((m.km / oldKm) * realKm).toFixed(1));
    if (lm && !m.isFinish) km = Number(kmAlong(coords, lm).toFixed(1));
    return { name: m.name, km, icon: m.icon, isFinish: !!m.isFinish };
  });
  const out = {
    id,
    points: simplified,
    distanceKm: realKm,
    elevationGainM: realAsc,
    milestones,
    meta: {
      oldKm,
      oldGain: route.elevationGainM,
      oldPoints: route.coordinates.length,
      newPoints: simplified.length,
      dpTol: TOL,
      brouterKm: realKm,
      simplifiedKm: Number(lengthKm(simplified).toFixed(2)),
    },
  };
  fs.writeFileSync(path.join(OUT, `${id}.json`), JSON.stringify(out));
  results.push({
    id,
    oldKm,
    newKm: realKm,
    gain: `${route.elevationGainM}->${realAsc}`,
    pts: `${route.coordinates.length}->${simplified.length}`,
    geomKm: out.meta.simplifiedKm,
  });
}
console.table(results);