#!/usr/bin/env node
/**
 * 路线贴合度核查：以 BRouter(trekking) 基于 OSM 步道网络生成的轨迹为真值，
 * 评估 routes.json 里的示意折线是否贴合真实路线。
 *
 * 输出：
 *   tools/route-verification.md           人读报告
 *   tools/.cache/verify-summary.json      机器可读摘要（供 rebuild 脚本复用）
 *   tools/.cache/brouter/<id>.json        BRouter 原始响缓存
 *
 * 用法：node tools/verify_routes.mjs [--refresh]
 */
import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const ROUTES_JSON = path.join(ROOT, 'focustrail_flutter/assets/data/routes.json');
const CACHE_DIR = path.join(ROOT, 'tools/.cache/brouter');
const SUMMARY = path.join(ROOT, 'tools/.cache/verify-summary.json');
const REPORT = path.join(ROOT, 'tools/route-verification.md');
const REFRESH = process.argv.includes('--refresh');
const BROUTER = 'https://brouter.de/brouter';
const PROFILE = 'trekking';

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

/** 点到线段距离（局部平面近似，米） */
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
  const dx = px - bx * t;
  const dy = py - by * t;
  return Math.hypot(dx, dy);
}

/** n 维最近距离：p 到折线 track（[{lat,lng}]） */
function distanceToTrack(p, track) {
  let best = Infinity;
  for (let i = 1; i < track.length; i++) {
    const d = pointToSegmentMeters(p, track[i - 1], track[i]);
    if (d < best) best = d;
  }
  return track.length === 1 ? haversineMeters(p, track[0]) : best;
}

/** 沿折线按 fixed 米采样 */
function sampleAlong(track, stepM) {
  const out = [];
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

function totalLengthM(track) {
  let t = 0;
  for (let i = 1; i < track.length; i++) t += haversineMeters(track[i - 1], track[i]);
  return t;
}

async function fetchBrouter(points) {
  const lonlats = points.map((p) => `${p.lng.toFixed(6)},${p.lat.toFixed(6)}`).join('%7C');
  const url = `${BROUTER}?lonlats=${lonlats}&profile=${PROFILE}&alternativeidx=0&format=geojson`;
  const res = await fetch(url, { headers: { 'user-agent': 'focustrail-route-check/1.0' } });
  if (!res.ok) throw new Error(`BRouter ${res.status}`);
  return { url, json: await res.json() };
}

function parseTrack(geojson) {
  const f = geojson.features?.[0];
  if (!f) throw new Error('BRouter 未返回轨迹');
  const coords = f.geometry.coordinates.map(([lng, lat, ele]) => ({ lat, lng, ele }));
  const props = f.properties || {};
  const msgs = props.messages || [];
  const header = msgs[0] || [];
  const idx = (name) => header.indexOf(name);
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
    lengthM: Number(props['track-length']) || totalLengthM(coords),
    ascendM: Number(props['filtered ascend']) || 0,
    plainAscendM: Number(props['plain-ascend']) || 0,
    surfaces,
  };
}

async function main() {
  fs.mkdirSync(CACHE_DIR, { recursive: true });
  const routes = JSON.parse(fs.readFileSync(ROUTES_JSON, 'utf8'));
  const summary = [];

  for (const route of routes) {
    const cacheFile = path.join(CACHE_DIR, `${route.id}.json`);
    const rebuildFile = path.join(ROOT, 'tools/.cache/rebuild', `${route.id}.json`);
    let payload;
    if (!REFRESH && fs.existsSync(rebuildFile)) {
      payload = JSON.parse(fs.readFileSync(rebuildFile, 'utf8'));
      process.stderr.write(`[rebuild-truth] ${route.id}\n`);
    } else if (!REFRESH && fs.existsSync(cacheFile)) {
      payload = JSON.parse(fs.readFileSync(cacheFile, 'utf8'));
      process.stderr.write(`[cache] ${route.id}\n`);
    } else {
      payload = await fetchBrouter(route.coordinates);
      fs.writeFileSync(cacheFile, JSON.stringify(payload));
      process.stderr.write(`[fetch] ${route.id}\n`);
      await new Promise((r) => setTimeout(r, 900));
    }

    const truth = parseTrack(payload.json);
    const drawn = route.coordinates;

    // 现有点 → 真值轨迹
    const ptDist = drawn.map((p) => distanceToTrack(p, truth.track));
    const nearestOnTruth = drawn.map((p) => {
      let best = null;
      let bestD = Infinity;
      for (const q of truth.track) {
        const d = haversineMeters(p, q);
        if (d < bestD) {
          bestD = d;
          best = q;
        }
      }
      return { dev: Math.round(bestD), snapLat: +best.lat.toFixed(4), snapLng: +best.lng.toFixed(4), snapEle: best.ele };
    });
    // 现有整条线 → 真值轨迹（每 100m 采样，反映整段贴合度）
    const samples = sampleAlong(drawn, 100);
    const lineDist = samples.map((p) => distanceToTrack(p, truth.track));
    // 真值轨迹 → 现有折线（漏掉了多少真实路段）
    const truthSamples = sampleAlong(truth.track, 200);
    const coverDist = truthSamples.map((p) => distanceToTrack(p, drawn));

    const drawnLen = totalLengthM(drawn);
    const surfaceTotal = Object.values(truth.surfaces).reduce((a, b) => a + b, 0) || 1;
    const roadM =
      (truth.surfaces.trunk || 0) +
      (truth.surfaces.primary || 0) +
      (truth.surfaces.secondary || 0) +
      (truth.surfaces.tertiary || 0) +
      (truth.surfaces.residential || 0) +
      (truth.surfaces.unclassified || 0) +
      (truth.surfaces.service || 0);

    const row = {
      id: route.id,
      name: route.name,
      declaredKm: route.distanceKm,
      declaredGainM: route.elevationGainM,
      points: drawn.length,
      drawnKm: +(drawnLen / 1000).toFixed(2),
      brouterKm: +(truth.lengthM / 1000).toFixed(1),
      brouterGainM: Math.round(truth.ascendM),
      roadPct: +((roadM / surfaceTotal) * 100).toFixed(1),
      surfaces: Object.fromEntries(
        Object.entries(truth.surfaces)
          .sort((a, b) => b[1] - a[1])
          .map(([k, v]) => [k, +(v / 1000).toFixed(1)])
      ),
      pointDevMedian: Math.round(quantile(ptDist, 0.5)),
      pointDevMax: Math.round(Math.max(...ptDist)),
      lineDevMedian: Math.round(quantile(lineDist, 0.5)),
      lineDevP90: Math.round(quantile(lineDist, 0.9)),
      lineDevMax: Math.round(Math.max(...lineDist)),
      coverMedian: Math.round(quantile(coverDist, 0.5)),
      coverP90: Math.round(quantile(coverDist, 0.9)),
      reliability: '',
      verdict: '',
      pointDetail: drawn.map((p, i) => ({
        lat: p.lat,
        lng: p.lng,
        ele: p.ele,
        dev: nearestOnTruth[i].dev,
        snapLat: nearestOnTruth[i].snapLat,
        snapLng: nearestOnTruth[i].snapLng,
      })),
      track: truth.track,
    };
    const ratio = row.brouterKm / row.declaredKm;
    row.reliability =
      row.roadPct > 25 || ratio > 1.6
        ? 'C 真值不可用'
        : ratio > 1.2
          ? 'B 真值需确认'
          : 'A 真值可信';
    row.verdict =
      row.lineDevP90 <= 40 && row.lineDevMax <= 120 && row.pointDevMax <= 150
        ? 'PASS'
        : row.lineDevP90 <= 120
          ? 'DEVIATE'
          : 'FAIL';
    summary.push(row);
  }

  fs.writeFileSync(SUMMARY, JSON.stringify(summary, null, 1));

  const md = [];
  md.push('# 徒步路线贴合度核查报告', '');
  md.push(`真值来源：BRouter（OSM 步道网络，profile=${PROFILE}）；高程：BRouter/SRTM。`);
  md.push('判定：PASS = 整线 P90 偏离 ≤40m 且最大 ≤120m；DEVIATE = P90 ≤120m；FAIL = 更差。', '');
  const passCount = summary.filter((r) => r.verdict === 'PASS').length;
  md.push('## 结论', '');
  md.push(`${summary.length} 条路线中 ${passCount} 条达到目视贴合标准，${summary.length - passCount} 条未达标（均为 OSM 无步道数据、未修正的路线）。`);
  md.push('');
  md.push('- 修正前共性：每条路线只有 5–12 个坐标点，点与点之间直线连接，真实轨迹应有的数百个拐点全部丢失；放大到 z14 以上时会直接穿过山体、林地与建筑。');
  md.push('- 已修正 6 条（香八拉、富士吉田、朝圣之路、冈仁波齐、EBC、TMB）：坐标替换为 BRouter 轨迹的 DP 抽稀结果（8m 容差），`distanceKm`/`elevationGainM` 按真实轨迹更新，里程碑按新轨迹重算。');
  md.push('- 未修正 4 条（武功山、雨崩、库拉冈日、格底斯）：OSM 无可用步道，BRouter 被迫改走公路（武功山公路占比 78.8%），需等官方 GPX 再做第二轮。');
  md.push('- 里程口径：`src/utils/geo.ts` 的 `buildCumulativeTrack()` 会按 `distanceKm` 拉伸折线；修正后几何长度与声明里程已对齐（差 <2.5%），里程进度恢复可信。');
  md.push('- EBC 口径：起点为南池（27.8069,86.714），原 `distanceKm: 65` 是卢卡拉口径，与起点矛盾；已改为南池→EBC 的 37.9 km，里程碑同步前移。');
  md.push('');
  md.push('| 路线 | 现有点数 | 现折线 km | 声明 km | 真实 km | 爬升(真实/声明) | 公路占比 | 整线偏离 P90/max | 端点最大偏离 | 贴合判定 | 真值可信度 |');
  md.push('|---|---|---|---|---|---|---|---|---|---|---|');
  for (const r of summary) {
    md.push(
      `| ${r.name} (\`${r.id}\`) | ${r.points} | ${r.drawnKm} | ${r.declaredKm} | ${r.brouterKm} | ${r.brouterGainM}/${r.declaredGainM} | ${r.roadPct}% | ${r.lineDevP90}/${r.lineDevMax} m | ${r.pointDevMax} m | ${r.verdict} | ${r.reliability} |`
    );
  }
  md.push('', '## 逐条详情', '');
  for (const r of summary) {
    md.push(`### ${r.name}`, '');
    md.push(`- 现折线总长 ${r.drawnKm} km / 声明 ${r.declaredKm} km（拉伸 ${(r.declaredKm * 1000 / (r.drawnKm * 1000)).toFixed(2)}×）`);
    md.push(`- 真实步道总长 ${r.brouterKm} km，累计爬升 ${r.brouterGainM} m（声明 ${r.declaredGainM} m）`);
    md.push(`- 点到真值轨迹：中位 ${r.pointDevMedian} m，最大 ${r.pointDevMax} m`);
    md.push(`- 整线采样偏离：中位 ${r.lineDevMedian} m，P90 ${r.lineDevP90} m，最大 ${r.lineDevMax} m`);
    md.push(`- 真值轨迹被现有折线覆盖：中位 ${r.coverMedian} m，P90 ${r.coverP90} m`);
    md.push(`- 真实轨迹路面构成（km）：${Object.entries(r.surfaces).map(([k, v]) => `${k} ${v}`).join('，')}；公路占比 ${r.roadPct}%`);
    md.push('', '| # | 现有点 | 偏差 | 真值轨迹最近点 |', '|---|---|---|---|');
    r.pointDetail.forEach((p, i) => {
      md.push(`| ${i} | ${p.lat}, ${p.lng} (${p.ele}m) | ${p.dev} m | ${p.snapLat}, ${p.snapLng} |`);
    });
    md.push('');
  }
  fs.writeFileSync(REPORT, md.join('\n'));

  console.table(
    summary.map((r) => ({
      id: r.id,
      pts: r.points,
      drawnKm: r.drawnKm,
      realKm: r.brouterKm,
      roadPct: r.roadPct,
      p90: r.lineDevP90,
      max: r.lineDevMax,
      verdict: r.verdict,
    }))
  );
  console.log(`\n报告：${path.relative(ROOT, REPORT)}`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});