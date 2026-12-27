/**
 * 路线几何公共工具（B0/B1 共用）：
 * - 球面距离与几何统计
 * - OSM route=hiking relation 拓扑拼接（端点建图、断点检测、环线闭合、支线忽略）
 * - 双约束简化（DP 容差 + 最大段长，回头弯强制保留）
 * - 坐标精度归一（lat/lng 5 位小数、ele 取整）
 *
 * 仅依赖 Node 标准库；被 tools/route-ingest.mjs、tools/route-quality.mjs、tools/route-check.mjs 引用。
 */
export const R = 6371000;
export const rad = (d) => (d * Math.PI) / 180;

export function haversine(a, b) {
  const dLat = rad(b.lat - a.lat);
  const dLng = rad((b.lng ?? b.lon) - (a.lng ?? a.lon));
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

export function pathLengthMeters(pts) {
  let s = 0;
  for (let i = 1; i < pts.length; i++) s += haversine(pts[i - 1], pts[i]);
  return s;
}

export function pointToSegmentMeters(p, a, b) {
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

function dedupeConsecutive(points, eps = 0.05) {
  const out = [];
  for (const p of points) {
    if (!out.length || haversine(out[out.length - 1], p) > eps) out.push(p);
  }
  return out;
}

/** 索引数组上的 DP（保留首尾与强制保留点） */
function dpIndices(points, tol, forced) {
  const n = points.length;
  const keep = new Uint8Array(n);
  keep[0] = 1;
  keep[n - 1] = 1;
  for (const i of forced) if (i > 0 && i < n - 1) keep[i] = 1;
  const kx = Math.cos(rad(points[0].lat)) * 111320;
  const ky = 110540;
  const perp = (p, a, b) => {
    const px = (p.lng - a.lng) * kx;
    const py = (p.lat - a.lat) * ky;
    const bx = (b.lng - a.lng) * kx;
    const by = (b.lat - a.lat) * ky;
    const l2 = bx * bx + by * by;
    let t = l2 ? (px * bx + py * by) / l2 : 0;
    t = Math.max(0, Math.min(1, t));
    return Math.hypot(px - bx * t, py - by * t);
  };
  // 强制保留点把折线切成多段分别 DP
  const anchors = [...new Set([...forced, 0, n - 1])].filter((i) => i >= 0 && i < n).sort((a, b) => a - b);
  for (let k = 0; k < anchors.length - 1; k++) {
    const st = [[anchors[k], anchors[k + 1]]];
    while (st.length) {
      const [a, b] = st.pop();
      let mx = 0;
      let idx = -1;
      for (let i = a + 1; i < b; i++) {
        if (keep[i]) continue;
        const d = perp(points[i], points[a], points[b]);
        if (d > mx) {
          mx = d;
          idx = i;
        }
      }
      if (idx > 0 && mx > tol) {
        keep[idx] = 1;
        st.push([a, idx], [idx, b]);
      }
    }
  }
  return keep;
}

function turnAngleDeg(a, b, c) {
  const kx = Math.cos(rad(b.lat)) * 111320;
  const ky = 110540;
  const v1x = (b.lng - a.lng) * kx;
  const v1y = (b.lat - a.lat) * ky;
  const v2x = (c.lng - b.lng) * kx;
  const v2y = (c.lat - b.lat) * ky;
  const n1 = Math.hypot(v1x, v1y);
  const n2 = Math.hypot(v2x, v2y);
  if (n1 < 1e-6 || n2 < 1e-6) return 0;
  const cos = Math.max(-1, Math.min(1, (v1x * v2x + v1y * v2y) / (n1 * n2)));
  return (Math.acos(cos) * 180) / Math.PI;
}

/**
 * 双约束简化：
 * 1) DP 容差 dpTol（默认 8m），回头弯（转角 > turnDeg）强制保留；
 * 2) 相邻保留点距离 > maxSeg 时，按原轨迹累计里程等分补点（从原轨迹插值，不改变走向）；
 * 3) 输出去掉连续重复点。
 */
export function simplifyDual(points, { dpTol = 8, maxSeg = 60, turnDeg = 90, maxPoints = 0 } = {}) {
  const src = dedupeConsecutive(points);
  if (src.length < 3) return densifySegments(src, maxSeg);
  const forced = new Set();
  for (let i = 1; i < src.length - 1; i++) {
    if (turnAngleDeg(src[i - 1], src[i], src[i + 1]) > turnDeg) forced.add(i);
  }
  const keep = dpIndices(src, dpTol, forced);
  const keptIdx = [];
  for (let i = 0; i < src.length; i++) if (keep[i]) keptIdx.push(i);
  const out = [];
  for (let k = 0; k < keptIdx.length - 1; k++) {
    const a = keptIdx[k];
    const b = keptIdx[k + 1];
    const pa = src[a];
    const pb = src[b];
    out.push({ lat: pa.lat, lng: pa.lng, ele: pa.ele ?? 0 });
    const dist = haversine(pa, pb);
    if (dist > maxSeg) {
      // 原轨迹区间累计里程，用于按里程等分补点（保证弧长与直线距离都 ≤ maxSeg）
      const cum = [0];
      for (let i = a + 1; i <= b; i++) cum.push(cum[cum.length - 1] + haversine(src[i - 1], src[i]));
      const total = cum[cum.length - 1] || dist;
      const pieces = Math.max(2, Math.ceil(Math.max(total, dist) / maxSeg));
      for (let p = 1; p < pieces; p++) {
        const target = (total * p) / pieces;
        let j = 1;
        while (j < cum.length - 1 && cum[j] < target) j++;
        const segLen = cum[j] - cum[j - 1] || 1;
        const t = Math.max(0, Math.min(1, (target - cum[j - 1]) / segLen));
        const q0 = src[a + j - 1];
        const q1 = src[a + j];
        out.push({
          lat: q0.lat + (q1.lat - q0.lat) * t,
          lng: q0.lng + (q1.lng - q0.lng) * t,
          ele: Math.round((q0.ele ?? 0) + ((q1.ele ?? 0) - (q0.ele ?? 0)) * t),
        });
      }
    }
  }
  const last = src[src.length - 1];
  out.push({ lat: last.lat, lng: last.lng, ele: last.ele ?? 0 });
  const deduped = dedupeConsecutive(out);
  if (maxPoints > 0 && deduped.length > maxPoints) {
    return resampleTrack(src, { maxSeg, maxPoints, turnDeg });
  }
  return deduped;
}

/**
 * 点数预算模式（超长路线）：沿弧长按 ≤ maxSeg 等距采样，再叠加最尖锐的回头弯点（按角度从大到小），
 * 总点数不超过 maxPoints。用于 TMB/Camino 等 DP 点数超预算的长线。
 */
function resampleTrack(src, { maxSeg, maxPoints, turnDeg }) {
  const n = src.length;
  const cum = new Float64Array(n);
  for (let i = 1; i < n; i++) cum[i] = cum[i - 1] + haversine(src[i - 1], src[i]);
  const total = cum[n - 1] || 0;
  const baseCount = Math.max(2, Math.ceil(total / maxSeg) + 1);
  // 候选回头弯：按角度降序
  const turnCands = [];
  for (let i = 1; i < n - 1; i++) {
    const ang = turnAngleDeg(src[i - 1], src[i], src[i + 1]);
    if (ang > turnDeg) turnCands.push({ km: cum[i], ang });
  }
  turnCands.sort((a, b) => b.ang - a.ang);
  const extra = Math.max(0, maxPoints - baseCount);
  const picked = turnCands.slice(0, extra);
  // 合并弧长位置（采样网格 + 回头弯点），去重
  const positions = [];
  const step = total / (baseCount - 1);
  for (let i = 0; i < baseCount; i++) positions.push(i * step);
  for (const t of picked) positions.push(t.km);
  positions.sort((a, b) => a - b);
  const merged = [];
  for (const p of positions) {
    if (!merged.length || p - merged[merged.length - 1] > 1.0) merged.push(p);
  }
  // 按弧长位置插值出点
  const out = [];
  let j = 0;
  for (const p of merged) {
    while (j < n - 2 && cum[j + 1] < p) j++;
    const segLen = cum[j + 1] - cum[j] || 1;
    const t = Math.max(0, Math.min(1, (p - cum[j]) / segLen));
    const a = src[j];
    const b = src[j + 1];
    out.push({
      lat: a.lat + (b.lat - a.lat) * t,
      lng: a.lng + (b.lng - a.lng) * t,
      ele: Math.round((a.ele ?? 0) + ((b.ele ?? 0) - (a.ele ?? 0)) * t),
    });
  }
  return dedupeConsecutive(out);
}

function densifySegments(points, maxSeg) {
  const out = [];
  for (let i = 0; i < points.length - 1; i++) {
    const a = points[i];
    const b = points[i + 1];
    out.push({ lat: a.lat, lng: a.lng, ele: a.ele ?? 0 });
    const dist = haversine(a, b);
    if (dist > maxSeg) {
      const pieces = Math.ceil(dist / maxSeg);
      for (let p = 1; p < pieces; p++) {
        const t = p / pieces;
        out.push({
          lat: a.lat + (b.lat - a.lat) * t,
          lng: a.lng + (b.lng - a.lng) * t,
          ele: Math.round((a.ele ?? 0) + ((b.ele ?? 0) - (a.ele ?? 0)) * t),
        });
      }
    }
  }
  const last = points[points.length - 1];
  if (last) out.push({ lat: last.lat, lng: last.lng, ele: last.ele ?? 0 });
  return dedupeConsecutive(out);
}

export function roundCoords(points) {
  return points.map((p) => ({
    lat: +p.lat.toFixed(5),
    lng: +p.lng.toFixed(5),
    ele: Math.round(p.ele ?? 0),
  }));
}

/**
 * 拓扑拼接 OSM relation 的 way 几何为一条主链。
 * - 端点距离 ≤ connectTol 视为连通（OSM 共享节点按 5 位小数精确匹配）；
 * - 无连通 way 时允许 ≤ maxGap 的断点连接（记录 gaps），否则停止；
 * - 环线（首尾 ≤ closeTol）显式闭合；
 * - role 为 approach/alternative 的 way 默认忽略（支线）。
 * 返回 { points, gaps, closed, usedWays, totalWays, droppedWays, lengthM }。
 */
export function stitchRelation(rel, { connectTol = 5, maxGap = 50, closeTol = 100, excludeRoles = ['approach', 'alternative'], startCoord = null } = {}) {
  const allWays = (rel.members || []).filter((m) => m.type === 'way' && Array.isArray(m.geometry) && m.geometry.length > 1);
  const ways = [];
  const seenWay = new Set();
  let skippedRole = 0;
  let skippedDup = 0;
  for (const m of allWays) {
    const role = String(m.role || '').toLowerCase();
    if (excludeRoles.includes(role)) {
      skippedRole++;
      continue;
    }
    let geom = m.geometry.map((q) => ({ lat: q.lat, lng: q.lon ?? q.lng }));
    geom = dedupeConsecutive(geom, 0.01);
    if (geom.length < 2) continue;
    // 同一几何的重复 way（无论方向）只保留一次
    const a = `${geom[0].lat.toFixed(5)},${geom[0].lng.toFixed(5)}`;
    const b = `${geom[geom.length - 1].lat.toFixed(5)},${geom[geom.length - 1].lng.toFixed(5)}`;
    const sig = a < b ? `${a}|${b}|${geom.length}` : `${b}|${a}|${geom.length}`;
    if (seenWay.has(sig)) { skippedDup++; continue; }
    seenWay.add(sig);
    ways.push({ id: m.ref, role, geom, len: pathLengthMeters(geom) });
  }
  const base = { gaps: [], closed: false, usedWays: 0, totalWays: allWays.length, droppedWays: allWays.length, lengthM: 0, points: [] };
  if (!ways.length) return base;
  if (ways.length === 1) {
    const g = ways[0].geom;
    const closed = haversine(g[0], g[g.length - 1]) <= closeTol;
    return { ...base, points: g, closed, usedWays: 1, droppedWays: allWays.length - 1, lengthM: ways[0].len };
  }

  // 端点建图：key 5 位小数（约 1m）；OSM 共享节点精确匹配
  const keyOf = (p) => `${p.lat.toFixed(5)},${p.lng.toFixed(5)}`;
  const nodes = new Map(); // key -> { coord, edges: [{way, end:0|1}] }
  const nodeOf = (p) => {
    const k = keyOf(p);
    let n = nodes.get(k);
    if (!n) { n = { coord: { lat: p.lat, lng: p.lng }, edges: [] }; nodes.set(k, n); }
    return n;
  };
  ways.forEach((w, i) => {
    w.a = nodeOf(w.geom[0]);
    w.b = nodeOf(w.geom[w.geom.length - 1]);
    w.a.edges.push({ way: w, end: 0 });
    w.b.edges.push({ way: w, end: 1 });
    w.idx = i;
  });

  function walk(startNode) {
    const used = new Set();
    let chain = [];
    let cur = startNode;
    let firstWay = true;
    const gaps = [];
    let guard = 0;
    while (guard++ < ways.length * 3) {
      // 当前节点上的未使用边：优先最长
      let cand = null;
      for (const e of cur.edges) {
        if (used.has(e.way)) continue;
        if (!cand || e.way.len > cand.way.len) cand = e;
      }
      if (cand) {
        used.add(cand.way);
        const g = cand.end === 0 ? cand.way.geom : [...cand.way.geom].reverse();
        if (!firstWay) chain = chain.concat(g.slice(1));
        else { chain = chain.concat(g); firstWay = false; }
        cur = cand.end === 0 ? cand.way.b : cand.way.a;
        continue;
      }
      // 无连通边：尝试 ≤ maxGap 的断点连接（取最近且最长）
      let best = null;
      for (const w of ways) {
        if (used.has(w)) continue;
        const d0 = haversine(cur.coord, w.geom[0]);
        const d1 = haversine(cur.coord, w.geom[w.geom.length - 1]);
        const d = Math.min(d0, d1);
        if (d <= maxGap && (!best || d < best.d || (d === best.d && w.len > best.w.len))) {
          best = { w, d, end: d1 < d0 ? 1 : 0 };
        }
      }
      if (!best) break;
      used.add(best.w);
      const g = best.end === 0 ? best.w.geom : [...best.w.geom].reverse();
      gaps.push({ distM: Math.round(best.d), from: cur.coord, to: g[0] });
      chain = chain.concat(g);
      cur = best.end === 0 ? best.w.b : best.w.a;
      firstWay = false;
    }
    return { chain, gaps, used: used.size, usedWays: used, lengthM: pathLengthMeters(chain) };
  }

  // 候选起点：奇数度节点（端点/岔口）；若全为偶数度（纯环线）则所有节点
  const allNodes = [...nodes.values()];
  const odd = allNodes.filter((n) => n.edges.length % 2 === 1);
  let starts = odd.length ? odd : allNodes;
  if (startCoord) {
    let near = null;
    let nd = Infinity;
    for (const n of allNodes) {
      const d = haversine(startCoord, n.coord);
      if (d < nd) { nd = d; near = n; }
    }
    if (near && nd <= 500) starts = [near, ...starts.filter((s) => s !== near)];
  }
  // 起点过多时抽样，控制耗时
  if (starts.length > 64) {
    const step = starts.length / 64;
    starts = Array.from({ length: 64 }, (_, i) => starts[Math.floor(i * step)]);
  }
  let best = null;
  for (const s of starts) {
    const r = walk(s);
    if (!best || r.lengthM > best.lengthM) best = r;
  }
  let chain = best.chain;
  let closed = false;
  const first = chain[0];
  const last = chain[chain.length - 1];
  if (chain.length > 2 && haversine(first, last) <= closeTol) {
    closed = true;
    if (haversine(first, last) > connectTol) chain.push({ lat: first.lat, lng: first.lng });
  }
  // 断点诊断：未使用且在 chain 端点 500m 内的 way 视为拓扑断链（而非远处支线），
  // 供 buildFromRelation 拒绝入库；仅记录距离，不自动直线连接。
  const orphanGaps = [];
  const ends = [chain[0], chain[chain.length - 1]];
  for (const w of ways) {
    if (best.usedWays.has(w)) continue;
    for (const q of [w.geom[0], w.geom[w.geom.length - 1]]) {
      const d = Math.min(...ends.map((e) => haversine(e, q)));
      if (d <= 500) orphanGaps.push({ distM: Math.round(d), from: ends[0], to: q, orphan: true });
      break;
    }
  }
  return {
    points: chain,
    gaps: [...best.gaps, ...orphanGaps],
    closed,
    usedWays: best.used,
    totalWays: allWays.length,
    droppedWays: allWays.length - best.used - skippedRole - skippedDup,
    lengthM: pathLengthMeters(chain),
  };
}

/** 地标点投影到轨迹：返回垂足处累计里程与偏差（米） */
export function kmAlong(points, target) {
  let acc = 0;
  let best = { km: 0, distM: Infinity };
  const kx = Math.cos(rad(target.lat)) * 111320;
  const ky = 110540;
  for (let i = 1; i < points.length; i++) {
    const a = points[i - 1];
    const b = points[i];
    const seg = haversine(a, b);
    const px = (target.lng - a.lng) * kx;
    const py = (target.lat - a.lat) * ky;
    const bx = (b.lng - a.lng) * kx;
    const by = (b.lat - a.lat) * ky;
    const len2 = bx * bx + by * by;
    let t = len2 ? (px * bx + py * by) / len2 : 0;
    t = Math.max(0, Math.min(1, t));
    const d = Math.hypot(px - bx * t, py - by * t);
    if (d < best.distM) best = { km: (acc + seg * t) / 1000, distM: d };
    acc += seg;
  }
  return best;
}

/**
 * 在 relation 端点图上求 startCoord → endCoord 的最长简单路径（覆盖尽量多支线）。
 * 用于环线/多支线景区 relation（如黄山路线）。图小（数十节点）时 DFS + 上界剪枝可行。
 */
export function longestPathRelation(rel, { startCoord, endCoord, connectTol = 5, excludeRoles = ['approach', 'alternative'], maxNodes = 400 } = {}) {
  const allWays = (rel.members || []).filter((m) => m.type === 'way' && Array.isArray(m.geometry) && m.geometry.length > 1);
  const ways = [];
  for (const m of allWays) {
    const role = String(m.role || '').toLowerCase();
    if (excludeRoles.includes(role)) continue;
    const geom = dedupeConsecutive(m.geometry.map((q) => ({ lat: q.lat, lng: q.lon ?? q.lng })), 0.01);
    if (geom.length < 2) continue;
    ways.push({ geom, len: pathLengthMeters(geom) });
  }
  if (!ways.length) return null;
  const nodes = [];
  const nodeMap = new Map();
  const keyOf = (p) => `${p.lat.toFixed(5)},${p.lng.toFixed(5)}`;
  const nodeOf = (p) => {
    const k = keyOf(p);
    if (nodeMap.has(k)) return nodeMap.get(k);
    const n = { id: nodes.length, coord: { lat: p.lat, lng: p.lng }, edges: [] };
    nodes.push(n);
    nodeMap.set(k, n);
    return n;
  };
  ways.forEach((w, i) => {
    const a = nodeOf(w.geom[0]);
    const b = nodeOf(w.geom[w.geom.length - 1]);
    w.a = a;
    w.b = b;
    w.i = i;
    a.edges.push({ way: w, to: b, dir: 0 });
    b.edges.push({ way: w, to: a, dir: 1 });
  });
  if (nodes.length > maxNodes) return null;
  const nearest = (coord) => {
    let best = null;
    let bd = Infinity;
    for (const n of nodes) {
      const d = haversine(coord, n.coord);
      if (d < bd) { bd = d; best = n; }
    }
    return { node: best, dist: bd };
  };
  const sn = nearest(startCoord);
  const en = nearest(endCoord);
  if (!sn.node || !en.node || sn.dist > 600 || en.dist > 600) return null;
  const totalLen = ways.reduce((s, w) => s + w.len, 0);
  const used = new Uint8Array(ways.length);
  const visited = new Uint8Array(nodes.length);
  const edgeSeq = [];
  let best = { len: -1, seq: null };
  let nodesVisited = 0;
  const deadline = Date.now() + 6000;
  function dfs(node, len) {
    nodesVisited++;
    if (nodesVisited % 4096 === 0 && Date.now() > deadline) return;
    if (node === en.node) {
      if (len > best.len) best = { len, seq: edgeSeq.slice() };
    }
    if (len + (totalLen - len) <= best.len) return; // 粗略上界（未用边总长 ≥ 剩余可用）
    for (const e of node.edges) {
      if (used[e.way.i] || visited[e.to.id]) continue;
      used[e.way.i] = 1;
      visited[e.to.id] = 1;
      edgeSeq.push(e);
      dfs(e.to, len + e.way.len);
      edgeSeq.pop();
      visited[e.to.id] = 0;
      used[e.way.i] = 0;
    }
  }
  visited[sn.node.id] = 1;
  dfs(sn.node, 0);
  if (!best.seq) return null;
  let points = [];
  for (const e of best.seq) {
    const g = e.dir === 0 ? e.way.geom : [...e.way.geom].reverse();
    points = points.length ? points.concat(g.slice(1)) : g.slice();
  }
  return { points, lengthM: best.len, startNode: sn.node.coord, endNode: en.node.coord, timedOut: Date.now() > deadline };
}

/** 离线几何统计（供 route-quality / route-check 共用） */
export function trackStats(points) {
  let lenM = 0;
  let maxSegM = 0;
  let over150 = 0;
  let over300 = 0;
  let maxSlope = 0;
  let maxEleJump = 0;
  let zeroSegs = 0;
  let maxEleJumpM = 0;
  const segs = [];
  for (let i = 1; i < points.length; i++) {
    const a = points[i - 1];
    const b = points[i];
    const d = haversine(a, b);
    segs.push(d);
    lenM += d;
    if (d > maxSegM) maxSegM = d;
    if (d > 150) over150++;
    if (d > 300) over300++;
    if (d < 0.05) zeroSegs++;
    const de = Math.abs((b.ele ?? 0) - (a.ele ?? 0));
    if (de > maxEleJump) maxEleJump = de;
    if (d > 0.5 && de > maxEleJumpM) maxEleJumpM = de;
    if (d > 1) {
      const slope = de / d;
      if (slope > maxSlope) maxSlope = slope;
    }
  }
  return {
    points: points.length,
    geometryKm: +(lenM / 1000).toFixed(2),
    maxSegmentM: Math.round(maxSegM),
    avgSegmentM: points.length > 1 ? Math.round(lenM / (points.length - 1)) : 0,
    segsOver150: over150,
    segsOver300: over300,
    zeroSegs,
    maxSlope: +maxSlope.toFixed(2),
    maxEleJumpM: Math.round(maxEleJump),
  };
}
