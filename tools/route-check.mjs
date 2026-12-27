#!/usr/bin/env node
/**
 * 路线核对一键入口（面向 Flutter 单一真源 focustrail_flutter/assets/data/routes.json）。
 *
 * 分层：
 *   L1 结构自检（离线、确定性）：坐标/海拔合法性、几何长度 vs 声明里程、里程碑单调与终点对齐、id 唯一。
 *   L2 路网投影对拍（BRouter/OSM 重算）：drawn 轨迹 vs BRouter 轨迹 → PASS/DEVIATE/FAIL + 真值可信度 A/B/C。
 *   L3 多真值三角交叉验证：
 *       - OSM 原始 route=hiking relation（Overpass 抓几何）
 *       - 本地真实 GPX（tools/.cache/truth-gpx/<id>.json）
 *       - 免费高程对表（Open-Elevation，粗校验累计爬升）
 *     将各真值对 drawn 的偏差与判定汇总，给“高置信通过 / 存疑 / 有问题 / 单真值”结论。
 *
 * 用法：
 *   node tools/route-check.mjs                 # L1 必跑；L2 有缓存才跑
 *   node tools/route-check.mjs --verify        # L1 + 联网抓 BRouter 做 L2
 *   node tools/route-check.mjs --osm-relation  # 加 OSM relation 真值（Overpass）
 *   node tools/route-check.mjs --elevation     # 加 Open-Elevation 高程粗校验
 *   node tools/route-check.mjs --gpx           # 加本地 GPX 真值（若有）
 *   node tools/route-check.mjs --full          # = --verify --osm-relation --elevation --gpx
 *   node tools/route-check.mjs --offline       # 仅 L1
 *   node tools/route-check.mjs --refresh       # 忽略所有缓存强制重抓
 *   node tools/route-check.mjs --strict        # L2/L3 出现 FAIL 也返回非 0
 *   node tools/route-check.mjs --only=fuji-yoshida,everest-ebc
 *
 * 输出：控制台分区表 + tools/.cache/route-check-summary.json
 * 更详细人读报告：node tools/verify_routes.mjs → tools/route-verification.md
 *
 * 容错原则：任一真值源/网络/解析失败 → 该源标“不可用”并降级，不影响其他路线与其他真值，绝不把“没抓到”当成“轨迹错”。
 */
import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const ROUTES_JSON = path.join(ROOT, 'focustrail_flutter/assets/data/routes.json');
const CACHE_ROOT = path.join(ROOT, 'tools/.cache');
const CACHE_BROUTER = path.join(CACHE_ROOT, 'route-check-brouter');
const CACHE_OSM = path.join(CACHE_ROOT, 'route-check-osm');
const CACHE_ELEV = path.join(CACHE_ROOT, 'route-check-elevation');
const GPX_DIR = path.join(CACHE_ROOT, 'truth-gpx');
const SUMMARY = path.join(CACHE_ROOT, 'route-check-summary.json');

const BROUTER = 'https://brouter.de/brouter';
const PROFILE = 'trekking';
const MAXVIA = 80;
const OVERPASS_EPS = [
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://overpass-api.de/api/interpreter',
];
const OPEN_ELEVATION = 'https://api.open-elevation.com/api/v1/lookup';

const argv = process.argv.slice(2);
const FLAG = (k) => argv.includes(k);
const OFFLINE = FLAG('--offline');
const VERIFY = FLAG('--verify');
const FULL = FLAG('--full');
const STRICT = FLAG('--strict');
const REFRESH = FLAG('--refresh');
const ENABLE_OSM = FLAG('--osm-relation') || FULL;
const ENABLE_ELEV = FLAG('--elevation') || FULL;
const ENABLE_GPX = FLAG('--gpx') || FULL;
const onlyArg = argv.find((a) => a.startsWith('--only='));
const ONLY = onlyArg ? new Set(onlyArg.slice('--only='.length).split(',').map((s) => s.trim())) : null;

const R = 6371000;
const rad = (d) => (d * Math.PI) / 180;

function haversineMeters(a, b) {
  const dLat = rad(b.lat - a.lat);
  const dLng = rad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

function pointToSegmentMeters(p, a, b) {
  const kx = Math.cos(rad(p.lat)) * 111320;
  const ky = 110540;
  const px = (p.lng - a.lng) * kx;
  const py = (p.lat - a.lat) * ky;
  const bx = (b.lng - a.lng) * kx;
  const by = (b.lat - a.lat) * ky;
  const len2 = bx * bx + by * by;
  let t = len2 ? (px * bx + py * by) / len2 : 0;
  t = Math.max(0, Math.min(1, t));
  return Math.hypot(px - bx * t, py - by * t);
}

function distanceToTrack(p, track) {
  if (track.length === 0) return Infinity;
  if (track.length === 1) return haversineMeters(p, track[0]);
  let best = Infinity;
  for (let i = 1; i < track.length; i++) {
    const d = pointToSegmentMeters(p, track[i - 1], track[i]);
    if (d < best) best = d;
  }
  return best;
}

function distanceToSegments(p, segments) {
  if (!segments.length) return Infinity;
  let best = Infinity;
  for (const s of segments) {
    const d = pointToSegmentMeters(p, s.a, s.b);
    if (d < best) best = d;
  }
  return best;
}

function sampleAlong(track, stepM) {
  const out = [];
  if (track.length < 2) return out;
  let acc = 0;
  let next = 0;
  for (let i = 1; i < track.length; i++) {
    const a = track[i - 1];
    const b = track[i];
    const seg = haversineMeters(a, b);
    while (acc + seg >= next) {
      const t = seg ? (next - acc) / seg : 0;
      out.push({ lat: a.lat + (b.lat - a.lat) * t, lng: a.lng + (b.lng - a.lng) * t });
      next += stepM;
    }
    acc += seg;
  }
  return out;
}

function quantile(arr, q) {
  if (!arr.length) return 0;
  const s = [...arr].sort((x, y) => x - y);
  return s[Math.min(s.length - 1, Math.floor(q * s.length))];
}
const maxOr0 = (arr) => (arr.length ? Math.max(...arr) : 0);

function thin(points, max) {
  if (points.length <= max) return points.map((p) => ({ lat: p.lat, lng: p.lng }));
  const step = (points.length - 1) / (max - 1);
  const out = [];
  for (let i = 0; i < max; i++) {
    const p = points[Math.round(i * step)];
    out.push({ lat: p.lat, lng: p.lng });
  }
  return out.filter((p, i, a) => i === 0 || p.lat !== a[i - 1].lat || p.lng !== a[i - 1].lng);
}

function parseTrack(geojson) {
  const f = geojson.features?.[0];
  if (!f) throw new Error('BRouter 未返回轨迹');
  const coords = f.geometry.coordinates.map(([lng, lat, ele]) => ({ lat, lng, ele }));
  const props = f.properties || {};
  const msgs = props.messages || [];
  const header = msgs[0] || [];
  const idx = (n) => header.indexOf(n);
  const iDist = idx('Distance');
  const iTags = idx('WayTags');
  const surfaces = {};
  if (msgs.length > 1 && iDist >= 0 && iTags >= 0) {
    for (const row of msgs.slice(1)) {
      const d = Number(row[iDist]) || 0;
      const tags = row[iTags] || '';
      const hw = (tags.match(/highway=([^|]+)/) || [])[1] || 'unknown';
      surfaces[hw] = (surfaces[hw] || 0) + d;
    }
  }
  return {
    track: coords,
    lengthM: Number(props['track-length']) || (coords.length > 1 ? sumLen(coords) : 0),
    ascendM: Number(props['filtered ascend']) || 0,
    surfaces,
  };
}
function sumLen(t) {
  let s = 0;
  for (let i = 1; i < t.length; i++) s += haversineMeters(t[i - 1], t[i]);
  return s;
}

/** drawn 折线 vs 连续 track：返回整线采样与端点偏差度量 */
function drawnVsTrack(drawn, track) {
  const lineDist = sampleAlong(drawn, 100).map((p) => distanceToTrack(p, track));
  const pointDist = drawn.map((p) => distanceToTrack(p, track));
  const coverDist = sampleAlong(track, 200).map((p) => distanceToTrack(p, drawn));
  return {
    lineP90: Math.round(quantile(lineDist, 0.9)),
    lineMax: Math.round(maxOr0(lineDist)),
    pointMax: Math.round(maxOr0(pointDist)),
    coverP90: Math.round(quantile(coverDist, 0.9)),
  };
}
function verdictOf(lineP90, lineMax, pointMax) {
  return lineP90 <= 40 && lineMax <= 120 && pointMax <= 150 ? 'PASS' : lineP90 <= 120 ? 'DEVIATE' : 'FAIL';
}

/* ----------------------------- L1 结构自检 ----------------------------- */
function medianOf(arr) {
  if (!arr.length) return 0;
  const s = [...arr].sort((a, b) => a - b);
  const m = Math.floor(s.length / 2);
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
}
function checkStructure(routes) {
  const out = [];
  const ids = new Set();
  for (const route of routes) {
    const fails = [];
    const warns = [];
    const pts = route.coordinates ?? [];
    if (ids.has(route.id)) fails.push('id 重复');
    ids.add(route.id);
    if (pts.length < 2) fails.push(`坐标点不足（${pts.length}）`);
    for (const p of pts) {
      if (!(p.lat >= -90 && p.lat <= 90) || !(p.lng >= -180 && p.lng <= 180)) { fails.push('坐标越界'); break; }
      if (!Number.isFinite(p.ele)) { fails.push('海拔非数值'); break; }
    }
    let geoM = 0;
    let maxSeg = 0;
    let over150 = 0;
    let over300 = 0;
    let zeroSegs = 0;
    let maxSlope = 0;
    let maxEleJump = 0;
    const segs = [];
    for (let i = 1; i < pts.length; i++) {
      const d = haversineMeters(pts[i - 1], pts[i]);
      segs.push(d);
      geoM += d;
      if (d > maxSeg) maxSeg = d;
      if (d > 150) over150++;
      if (d > 300) over300++;
      if (d < 0.05) zeroSegs++;
      const de = Math.abs((pts[i].ele ?? 0) - (pts[i - 1].ele ?? 0));
      if (de > maxEleJump) maxEleJump = de;
      if (d > 0.5 && de / d > maxSlope) maxSlope = de / d;
    }
    for (let i = 0; i < segs.length; i++) {
      const d = segs[i];
      if (d > 300) { fails.push(`单段 ${Math.round(d)}m > 300m @#${i + 1}`); continue; }
      if (d > 150) warns.push(`单段 ${Math.round(d)}m > 150m @#${i + 1}`);
      if (d > 120) {
        const near = [];
        for (let j = Math.max(0, i - 10); j <= Math.min(segs.length - 1, i + 10); j++) if (j !== i) near.push(segs[j]);
        if (near.length >= 3) {
          const med = medianOf(near);
          if (d > Math.max(120, 5 * med)) fails.push(`疑似跳跃段 ${Math.round(d)}m（邻域中位 ${Math.round(med)}m）@#${i + 1}`);
        }
      }
    }
    for (let i = 1; i < pts.length; i++) {
      const d = segs[i - 1];
      const de = Math.abs((pts[i].ele ?? 0) - (pts[i - 1].ele ?? 0));
      if (d > 0.5 && de / d > 1.2) fails.push(`海拔坡度 ${(de / d).toFixed(2)} > 1.2 @#${i}`);
      if (de > 250) fails.push(`海拔跳变 ${Math.round(de)}m > 250m @#${i}`);
    }
    if (pts.length > 2) {
      const closeD = haversineMeters(pts[0], pts[pts.length - 1]);
      const lastSeg = segs[segs.length - 1] ?? 0;
      if (closeD <= 300 && lastSeg > 300) fails.push(`环线首尾 ${Math.round(closeD)}m 但末段 ${Math.round(lastSeg)}m（未显式闭合）`);
    }
    if (zeroSegs > 0) warns.push(`连续重复点 ${zeroSegs} 处`);
    const geoKm = +(geoM / 1000).toFixed(2);
    const declKm = route.distanceKm;
    if (!(declKm > 0)) fails.push('distanceKm 必须 > 0');
    if (!(route.elevationGainM > 0)) fails.push('elevationGainM 必须 > 0');
    const ms = route.milestones ?? [];
    if (!ms.length) fails.push('缺少里程碑');
    else {
      if (ms[0].km !== 0) fails.push('首个里程碑 km 非 0');
      for (let i = 1; i < ms.length; i++) {
        if (!(ms[i].km > ms[i - 1].km)) fails.push(`里程碑 km 非递增 @#${i}`);
        if (ms[i].km - ms[i - 1].km < 0.5 - 1e-9) fails.push(`里程碑间距 < 0.5km @#${i}`);
      }
      const last = ms[ms.length - 1];
      if (!last.isFinish) fails.push('末个里程碑未标记 isFinish');
      if (Math.abs(last.km - declKm) > 0.1 + 1e-9) fails.push(`末里程碑 ${last.km} ≠ distanceKm ${declKm}`);
    }
    const ratio = declKm > 0 ? geoKm / declKm : 0;
    if (declKm > 0 && (ratio < 0.98 || ratio > 1.02)) fails.push(`几何长度 ${geoKm}km 与声明 ${declKm}km 不符（比 ${ratio.toFixed(3)}，需 0.98–1.02）`);
    const issues = [...fails, ...warns];
    const level = fails.length ? 'FAIL' : warns.length ? 'WARN' : 'PASS';
    out.push({ id: route.id, name: route.name, pts: pts.length, geoKm, declKm, ratio: +ratio.toFixed(3), gain: route.elevationGainM, maxSegM: Math.round(maxSeg), over150, maxSlope: +maxSlope.toFixed(2), maxEleJump: Math.round(maxEleJump), level, issues, fails, warns });
  }
  return out;
}

/* ----------------------------- L2 BRouter ----------------------------- */
async function getBrouter(route) {
  const cacheFile = path.join(CACHE_BROUTER, `${route.id}.json`);
  if (!REFRESH && fs.existsSync(cacheFile)) return JSON.parse(fs.readFileSync(cacheFile, 'utf8'));
  const via = thin(route.coordinates, MAXVIA);
  const lonlats = via.map((p) => `${p.lng.toFixed(6)},${p.lat.toFixed(6)}`).join('%7C');
  const url = `${BROUTER}?lonlats=${lonlats}&profile=${PROFILE}&alternativeidx=0&format=geojson`;
  const res = await fetch(url, { headers: { 'user-agent': 'focustrail-route-check/1.0' }, signal: AbortSignal.timeout(45000) });
  if (!res.ok) throw new Error(`BRouter ${res.status}`);
  const json = await res.json();
  fs.mkdirSync(CACHE_BROUTER, { recursive: true });
  const payload = { url, json };
  fs.writeFileSync(cacheFile, JSON.stringify(payload));
  await new Promise((r) => setTimeout(r, 700));
  return payload;
}
async function checkBrouter(routes) {
  const out = [];
  for (const route of routes) {
    try {
      const payload = await getBrouter(route);
      const truth = parseTrack(payload.json);
      if (truth.track.length < 2) throw new Error('BRouter 轨迹点不足');
      const m = drawnVsTrack(route.coordinates, truth.track);
      const surfaceTotal = Object.values(truth.surfaces).reduce((a, b) => a + b, 0) || 1;
      const roadM = ['trunk', 'primary', 'secondary', 'tertiary', 'residential', 'unclassified', 'service'].reduce((a, k) => a + (truth.surfaces[k] || 0), 0);
      const roadPct = +((roadM / surfaceTotal) * 100).toFixed(1);
      const brouterKm = +(truth.lengthM / 1000).toFixed(1);
      const ratio = route.distanceKm > 0 ? brouterKm / route.distanceKm : 0;
      const reliability = roadPct > 25 || ratio > 1.6 ? 'C' : ratio > 1.2 ? 'B' : 'A';
      out.push({ id: route.id, ok: true, brouterKm, brouterGainM: Math.round(truth.ascendM), roadPct, ...m, verdict: verdictOf(m.lineP90, m.lineMax, m.pointMax), reliability });
    } catch (e) {
      out.push({ id: route.id, ok: false, error: String(e?.message || e) });
    }
  }
  return out;
}

/* ----------------------------- L3a OSM relation ----------------------------- */
function osmSegments(rel) {
  const segs = [];
  for (const m of rel.members || []) {
    if (m.type !== 'way' || !Array.isArray(m.geometry)) continue;
    const g = m.geometry.map((q) => ({ lat: q.lat, lng: q.lon }));
    for (let i = 1; i < g.length; i++) segs.push({ a: g[i - 1], b: g[i] });
  }
  return segs;
}
async function overpass(query) {
  let lastErr;
  for (const ep of OVERPASS_EPS) {
    try {
      const res = await fetch(ep, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'user-agent': 'focustrail-route-check/1.0' },
        body: 'data=' + encodeURIComponent(query),
        signal: AbortSignal.timeout(60000),
      });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      return await res.json();
    } catch (e) {
      lastErr = e;
    }
  }
  throw new Error(`Overpass 全部端点失败：${lastErr?.message || lastErr}`);
}
async function checkOsm(route) {
  const cacheFile = path.join(CACHE_OSM, `${route.id}.json`);
  if (!REFRESH && fs.existsSync(cacheFile)) return { id: route.id, ...JSON.parse(fs.readFileSync(cacheFile, 'utf8')) };
  try {
    const lats = route.coordinates.map((p) => p.lat);
    const lngs = route.coordinates.map((p) => p.lng);
    const pad = 0.01;
    const bbox = `${Math.min(...lats) - pad},${Math.min(...lngs) - pad},${Math.max(...lats) + pad},${Math.max(...lngs) + pad}`;
    const q = `[out:json][timeout:60];relation["route"="hiking"](${bbox});out geom;`;
    const data = await overpass(q);
    const rels = (data.elements || []).filter((e) => e.type === 'relation');
    // 合并 bbox 内所有 route=hiking relation 的线段作为 OSM 步道网集合。
    // 避免“单条 relation 只是整条路线的子段/分支”（如富士山按吉田/河口湖/須走分段建模）导致的选错误判。
    const allSegs = [];
    for (const rel of rels) allSegs.push(...osmSegments(rel));
    const samples = sampleAlong(route.coordinates, 100);
    const probe = samples.length >= 5 ? samples : route.coordinates.map((p) => ({ lat: p.lat, lng: p.lng }));
    let result;
    if (allSegs.length === 0) {
      result = { matched: false, relationCount: rels.length, note: 'bbox 内无 route=hiking relation 几何' };
    } else {
      const dists = probe.map((p) => distanceToSegments(p, allSegs));
      const cover = dists.filter((d) => d <= 50).length / dists.length;
      const lineP90 = Math.round(quantile(dists, 0.9));
      const lineMax = Math.round(maxOr0(dists));
      const pointMax = Math.round(maxOr0(route.coordinates.map((p) => distanceToSegments(p, allSegs))));
      // OSM relation 仅含“被整理进徒步 relation”的 way，天然覆盖不全，不能因缺段判路线错。
      // 三态：PASS=高度贴合；PARTIAL=部分覆盖(relation 可能不全，仅参考，不否定)；LOW=大部分不在徒步路网(疑似有问题)。
      let verdict;
      if (cover >= 0.9 && lineP90 <= 60) verdict = 'PASS';
      else if (cover < 0.4 || lineP90 > 300) verdict = 'LOW';
      else verdict = 'PARTIAL';
      result = { matched: cover >= 0.5, relation: `OSM 步道网(${rels.length}条relation)`, relationCount: rels.length, cover: +(cover * 100).toFixed(0), lineP90, lineMax, pointMax, verdict };
    }
    fs.mkdirSync(CACHE_OSM, { recursive: true });
    fs.writeFileSync(cacheFile, JSON.stringify(result));
    return { id: route.id, ...result };
  } catch (e) {
    return { id: route.id, matched: false, error: String(e?.message || e), unavailable: true };
  }
}

/* ----------------------------- L3b 本地 GPX ----------------------------- */
function checkGpx(route) {
  const f = path.join(GPX_DIR, `${route.id}.json`);
  if (!fs.existsSync(f)) return { id: route.id, available: false, note: '无本地 GPX（可放 tools/.cache/truth-gpx/<id>.json）' };
  try {
    const pts = JSON.parse(fs.readFileSync(f, 'utf8'));
    if (!Array.isArray(pts) || pts.length < 2) throw new Error('GPX 点不足');
    const track = pts.map((p) => ({ lat: Number(p.lat), lng: Number(p.lng) }));
    if (track.some((p) => !Number.isFinite(p.lat) || !Number.isFinite(p.lng))) throw new Error('GPX 坐标非法');
    const m = drawnVsTrack(route.coordinates, track);
    return { id: route.id, available: true, points: track.length, ...m, verdict: verdictOf(m.lineP90, m.lineMax, m.pointMax) };
  } catch (e) {
    return { id: route.id, available: false, error: String(e?.message || e) };
  }
}

/* ----------------------------- L3c 高程粗校验 ----------------------------- */
function gainFromElev(elevs) {
  let g = 0;
  for (let i = 1; i < elevs.length; i++) {
    const d = elevs[i] - elevs[i - 1];
    if (d > 8) g += d; // 忽略 <8m 噪声起伏
  }
  return Math.round(g);
}
async function checkElev(route) {
  const cacheFile = path.join(CACHE_ELEV, `${route.id}.json`);
  try {
    let payload;
    if (!REFRESH && fs.existsSync(cacheFile)) {
      payload = JSON.parse(fs.readFileSync(cacheFile, 'utf8'));
    } else {
      const pts = thin(route.coordinates, 60); // 抽稀控制额度
      const body = JSON.stringify({ locations: pts.map((p) => ({ latitude: p.lat, longitude: p.lng })) });
      let j = null;
      let lastErr = null;
      for (let attempt = 0; attempt < 3; attempt++) {
        try {
          const res = await fetch(OPEN_ELEVATION, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'user-agent': 'focustrail-route-check/1.0' },
            body,
            signal: AbortSignal.timeout(30000),
          });
          if (res.status === 429) throw new Error('Open-Elevation 限额(429)');
          if (!res.ok) throw new Error(`Open-Elevation HTTP ${res.status}`);
          j = await res.json();
          lastErr = null;
          break;
        } catch (e) {
          lastErr = e;
          if (String(e?.message).includes('429')) break;
          await new Promise((r) => setTimeout(r, 1200 * (attempt + 1)));
        }
      }
      if (lastErr || !j) throw lastErr || new Error('Open-Elevation 无响应');
      const elevs = (j.results || []).map((r) => Number(r.elevation) || 0);
      if (elevs.length < 2) throw new Error('高程返回点不足');
      payload = { pts, elevs };
      fs.mkdirSync(CACHE_ELEV, { recursive: true });
      fs.writeFileSync(cacheFile, JSON.stringify(payload));
    }
    const approx = gainFromElev(payload.elevs);
    const ratio = route.elevationGainM > 0 ? approx / route.elevationGainM : 0;
    const flag = ratio < 0.4 || ratio > 2.5 ? '疑似不符' : '合理范围(粗)';
    return { id: route.id, available: true, declGain: route.elevationGainM, approxGain: approx, ratio: +ratio.toFixed(2), flag, sampled: payload.pts.length };
  } catch (e) {
    return { id: route.id, available: false, error: String(e?.message || e) };
  }
}

/* ----------------------------- 三角交叉验证结论 ----------------------------- */
function triangle(truths) {
  const all = (truths || []).filter((t) => t && t.verdict);
  const voters = all.filter((t) => t.polarity === 'pos' || t.polarity === 'neg');
  const sources = all.map((t) => `${t.source}:${t.verdict}`);
  if (voters.length === 0) {
    if (all.some((t) => t.polarity === 'neutral')) return { level: '参考', label: '参考不足(PARTIAL)', sources };
    return { level: '无', label: '无可用真值', sources };
  }
  const pos = voters.filter((t) => t.polarity === 'pos').length;
  const neg = voters.filter((t) => t.polarity === 'neg').length;
  let label;
  if (voters.length === 1) label = pos ? '单真值·通过' : '单真值·疑似问题';
  else if (neg === 0) label = '高置信·通过';
  else if (pos === 0) label = '高置信·有问题';
  else label = '真值冲突·存疑';
  return { level: voters.length >= 2 ? '交叉' : '单源', label, sources };
}

/* ----------------------------- 主流程 ----------------------------- */
async function main() {
  const all = JSON.parse(fs.readFileSync(ROUTES_JSON, 'utf8'));
  const routes = ONLY ? all.filter((r) => ONLY.has(r.id)) : all;
  if (ONLY && routes.length === 0) {
    console.error(`--only 未匹配到路线：${[...ONLY].join(',')}`);
    process.exitCode = 1;
    return;
  }

  const l1 = checkStructure(routes);

  let l2 = [];
  let l2Status = 'skipped';
  const hasBrouterCache = fs.existsSync(CACHE_BROUTER) && routes.some((r) => fs.existsSync(path.join(CACHE_BROUTER, `${r.id}.json`)));
  const wantL2 = !OFFLINE && (VERIFY || FULL || hasBrouterCache);
  if (wantL2) {
    console.error('L2 BRouter 对拍中…');
    l2 = await checkBrouter(routes);
    l2Status = 'ran';
  } else if (!OFFLINE) {
    console.error('L2 跳过：无 BRouter 缓存。首次请加 --verify（或 --full）。');
  }

  let osm = [];
  if (ENABLE_OSM && !OFFLINE) {
    console.error('L3a OSM relation 抓取与匹配中…');
    for (const r of routes) osm.push(await checkOsm(r));
  }
  let gpxs = [];
  if (ENABLE_GPX && !OFFLINE) for (const r of routes) gpxs.push(checkGpx(r));
  let elevs = [];
  if (ENABLE_ELEV && !OFFLINE) {
    console.error('L3c Open-Elevation 高程粗校验中…');
    for (const r of routes) elevs.push(await checkElev(r));
  }

  const byId = (arr) => new Map(arr.map((x) => [x.id, x]));
  const m2 = byId(l2), mo = byId(osm), mg = byId(gpxs), me = byId(elevs);

  console.log('\n=== 表A  L1 结构自检 + L2 BRouter 对拍 ===');
  console.table(
    l1.map((r) => {
      const b = m2.get(r.id) || {};
      return {
        id: r.id, pts: r.pts, geoKm: r.geoKm, declKm: r.declKm, ratio: r.ratio, maxSegM: r.maxSegM, L1: r.level,
        '真值km': b.ok ? b.brouterKm : b.error ? 'ERR' : '-',
        '公路%': b.ok ? b.roadPct : '-',
        'P90/max': b.ok ? `${b.lineP90}/${b.lineMax}` : '-',
        '判定': b.ok ? b.verdict : b.error ? 'ERR' : '-',
        '可信度': b.ok ? b.reliability : '-',
      };
    })
  );

  if (ENABLE_OSM && !OFFLINE) {
    console.log('\n=== 表B  L3a OSM 原始 route=hiking relation ===');
    console.table(
      osm.map((o) => ({
        id: o.id,
        relation: o.error ? 'ERR' : o.unavailable ? '不可用' : o.verdict ? o.relation : '未匹配',
        '覆盖率%': o.verdict ? o.cover : '-',
        'P90/max': o.verdict ? `${o.lineP90}/${o.lineMax}` : '-',
        '判定': o.verdict ? o.verdict : o.error || o.note || '-',
        '候选数': o.relationCount ?? '-',
      }))
    );
  }
  if (ENABLE_GPX && !OFFLINE) {
    console.log('\n=== 表C  L3b 本地真实 GPX ===');
    console.table(
      gpxs.map((g) => ({
        id: g.id,
        GPX: g.available ? `${g.points}点` : g.note || g.error || '无',
        'P90/max': g.available ? `${g.lineP90}/${g.lineMax}` : '-',
        '判定': g.available ? g.verdict : '-',
      }))
    );
  }
  if (ENABLE_ELEV && !OFFLINE) {
    console.log('\n=== 表D  L3c 高程粗校验（Open-Elevation/SRTM，仅供参考）===');
    console.table(
      elevs.map((e) => ({
        id: e.id,
        '声明爬升m': e.declGain ?? '-',
        '参考爬升m': e.available ? e.approxGain : '不可用',
        '比值': e.available ? e.ratio : '-',
        '提示': e.available ? e.flag : e.error || '-',
      }))
    );
  }

  // 三角交叉验证汇总
  const tri = [];
  for (const r of l1) {
    const b = m2.get(r.id);
    const o = mo.get(r.id);
    const g = mg.get(r.id);
    const truths = [];
    const pol = (v) => (v === 'PASS' ? 'pos' : v === 'FAIL' ? 'neg' : 'neutral');
    if (b && b.ok && b.reliability !== 'C') truths.push({ source: 'BRouter', verdict: b.verdict, polarity: pol(b.verdict) });
    const oPol = o && o.verdict ? (o.verdict === 'PASS' ? 'pos' : o.verdict === 'LOW' ? 'neg' : 'neutral') : null;
    if (o && o.verdict) truths.push({ source: 'OSM-relation', verdict: o.verdict, polarity: oPol });
    if (g && g.available) truths.push({ source: 'GPX', verdict: g.verdict, polarity: pol(g.verdict) });
    tri.push({ id: r.id, ...triangle(truths) });
  }
  if ((ENABLE_OSM || ENABLE_GPX) && !OFFLINE) {
    console.log('\n=== 表E  三角交叉验证结论（BRouter × OSM-relation × GPX；C 级真值不计入）===');
    console.table(tri.map((t) => ({ id: t.id, 可用真值: t.sources.length ? t.sources.join(' , ') : '无', 结论: t.label })));
  }

  // 摘要落盘
  fs.mkdirSync(CACHE_ROOT, { recursive: true });
  fs.writeFileSync(
    SUMMARY,
    JSON.stringify(
      { generatedAt: new Date().toISOString(), routes: routes.length, l2Status, enable: { osm: ENABLE_OSM, gpx: ENABLE_GPX, elevation: ENABLE_ELEV }, l1, l2, osm, gpx: gpxs, elevation: elevs, triangle: tri },
      null,
      2
    )
  );
  console.log(`\n机器可读摘要：${path.relative(ROOT, SUMMARY)}`);
  console.log('详细人读报告：node tools/verify_routes.mjs  →  tools/route-verification.md');

  const l1Fail = l1.filter((r) => r.level === 'FAIL');
  const l1Warn = l1.filter((r) => r.level === 'WARN');
  if (l1Warn.length) {
    console.log('\n[L1 WARN] 几何/结构警告：');
    for (const r of l1Warn) for (const m of r.warns || r.issues) console.log(`  - ${r.id}: ${m}`);
  }
  if (l1Fail.length) {
    console.log('\n[L1 FAIL] 几何/结构失败：');
    for (const r of l1Fail) for (const m of r.fails || r.issues) console.log(`  - ${r.id}: ${m}`);
  }
  let code = 0;
  if (l1Fail.length) code = 1;
  if (STRICT) {
    if (l2Status === 'ran' && l2.some((r) => r.ok && r.verdict === 'FAIL')) code = 1;
    if (tri.some((t) => t.label === '高置信·有问题')) code = 1;
  }
  process.exitCode = code;
}

main().catch((e) => {
  console.error('route-check 发生未捕获错误：', e);
  process.exit(1);
});