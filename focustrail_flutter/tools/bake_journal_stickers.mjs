// T3a 预烘焙：wandernote stickerCutout.ts 算法的 Node 复刻 × 24 成就贴纸。
// 产出：assets/journal/stickers/ach-<id>.png（透明 die-cut PNG）
//       lib/domain/models/journal_sticker_assets.dart（width/height/silhouettePath 常量）
// 运行：node tools/bake_journal_stickers.mjs
// 说明：白色 die-cut 描边用「alpha 圆盘膨胀」实现，与源 28 步径向 stamping 等价且更平滑；
//       silhouettePath 走源同款 marching-squares + 双轮 Chaikin，逐行照抄。
import { createRequire } from 'node:module';
import { readFileSync, writeFileSync, mkdirSync, rmSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const here = dirname(fileURLToPath(import.meta.url));
const flutterRoot = join(here, '..');
const sourceRoot = 'D:/360Downloads/拾光手账-·-wandernote/src';
const tsLib = '<repo>/web/node_modules/typescript/lib/typescript.js';
const sharpLib = '<repo>/web/node_modules/sharp/dist/index.cjs';
const outDir = join(flutterRoot, 'assets/journal/stickers');
const outMetaDart = join(flutterRoot, 'lib/domain/models/journal_sticker_assets.dart');

const ts = require(tsLib);
const sharp = require(sharpLib);

// 转译 achievements.ts（仅取 ACHIEVEMENTS 数据；类型导入会被 elision 移除）。
{
  const src = readFileSync(join(sourceRoot, 'data/achievements.ts'), 'utf8');
  const { outputText } = ts.transpileModule(src, {
    compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 },
  });
  const buildDir = join(here, '.sticker_build');
  if (existsSync(buildDir)) rmSync(buildDir, { recursive: true, force: true });
  mkdirSync(buildDir, { recursive: true });
  writeFileSync(join(buildDir, 'achievements.cjs'), outputText);
}

const { ACHIEVEMENTS } = require('./.sticker_build/achievements.cjs');

// ---------------------------------------------------------------------------
// 与 TS 同款轮廓提取（marching squares + 邻接链环 + 双轮 Chaikin）
// ---------------------------------------------------------------------------
function extractSmoothContourPath(mask, w, h, scaleFactor) {
  const segments = [];
  const at = (x, y) => (x >= 0 && y >= 0 && x < w && y < h ? mask[y * w + x] : 0);
  const addSeg = (x1, y1, x2, y2) => segments.push([x1, y1, x2, y2]);

  for (let y = -1; y < h; y++) {
    for (let x = -1; x < w; x++) {
      const tl = at(x, y);
      const tr = at(x + 1, y);
      const br = at(x + 1, y + 1);
      const bl = at(x, y + 1);
      const code = (tl << 3) | (tr << 2) | (br << 1) | bl;
      if (code === 0 || code === 15) continue;

      const topX = x * 2 + 1, topY = y * 2;
      const rightX = (x + 1) * 2, rightY = y * 2 + 1;
      const bottomX = x * 2 + 1, bottomY = (y + 1) * 2;
      const leftX = x * 2, leftY = y * 2 + 1;

      switch (code) {
        case 1: case 14: addSeg(leftX, leftY, bottomX, bottomY); break;
        case 2: case 13: addSeg(bottomX, bottomY, rightX, rightY); break;
        case 3: case 12: addSeg(leftX, leftY, rightX, rightY); break;
        case 4: case 11: addSeg(topX, topY, rightX, rightY); break;
        case 5: addSeg(leftX, leftY, topX, topY); addSeg(bottomX, bottomY, rightX, rightY); break;
        case 6: case 9: addSeg(topX, topY, bottomX, bottomY); break;
        case 7: case 8: addSeg(leftX, leftY, topX, topY); break;
        case 10: addSeg(topX, topY, rightX, rightY); addSeg(leftX, leftY, bottomX, bottomY); break;
      }
    }
  }

  if (segments.length === 0) return '';

  const key = (x, y) => `${x},${y}`;
  const adj = new Map();
  segments.forEach(([x1, y1, x2, y2], idx) => {
    const k1 = key(x1, y1);
    const k2 = key(x2, y2);
    if (!adj.has(k1)) adj.set(k1, []);
    if (!adj.has(k2)) adj.set(k2, []);
    adj.get(k1).push(idx);
    adj.get(k2).push(idx);
  });

  const used = new Uint8Array(segments.length);
  const loops = [];

  for (let i = 0; i < segments.length; i++) {
    if (used[i]) continue;
    used[i] = 1;
    const [sx, sy, nx, ny] = segments[i];
    const pts = [[sx * 0.5, sy * 0.5], [nx * 0.5, ny * 0.5]];
    let curX = nx;
    let curY = ny;

    for (let guard = 0; guard < segments.length + 2; guard++) {
      if (curX === sx && curY === sy) break;
      const candidates = adj.get(key(curX, curY)) ?? [];
      let nextIdx = -1;
      for (const c of candidates) {
        if (!used[c]) { nextIdx = c; break; }
      }
      if (nextIdx === -1) break;
      used[nextIdx] = 1;
      const [ax, ay, bx, by] = segments[nextIdx];
      if (ax === curX && ay === curY) { curX = bx; curY = by; }
      else { curX = ax; curY = ay; }
      pts.push([curX * 0.5, curY * 0.5]);
    }

    if (pts.length >= 16) loops.push(pts);
  }

  const pathParts = [];
  for (const rawLoop of loops) {
    let pts = rawLoop.filter((_, idx) => idx % 2 === 0);
    if (pts.length < 6) pts = rawLoop;

    for (let pass = 0; pass < 2; pass++) {
      const smoothed = [];
      for (let i = 0; i < pts.length; i++) {
        const p0 = pts[i];
        const p1 = pts[(i + 1) % pts.length];
        smoothed.push([p0[0] * 0.75 + p1[0] * 0.25, p0[1] * 0.75 + p1[1] * 0.25]);
        smoothed.push([p0[0] * 0.25 + p1[0] * 0.75, p0[1] * 0.25 + p1[1] * 0.75]);
      }
      pts = smoothed;
    }

    const cmds = pts
      .map(([px, py], idx) => `${idx === 0 ? 'M' : 'L'}${(px * scaleFactor).toFixed(1)},${(py * scaleFactor).toFixed(1)}`)
      .join(' ');
    pathParts.push(`${cmds} Z`);
  }

  return pathParts.join(' ');
}

function dilateMask(src, w, h, radius) {
  const out = new Uint8Array(w * h);
  const r2 = radius * radius;
  const offsets = [];
  for (let dy = -radius; dy <= radius; dy++) {
    for (let dx = -radius; dx <= radius; dx++) {
      if (dx * dx + dy * dy <= r2) offsets.push([dx, dy]);
    }
  }
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (!src[y * w + x]) continue;
      for (const [dx, dy] of offsets) {
        const nx = x + dx;
        const ny = y + dy;
        if (nx >= 0 && ny >= 0 && nx < w && ny < h) out[ny * w + nx] = 1;
      }
    }
  }
  return out;
}

// ---------------------------------------------------------------------------
// crop 区域（与 TS getCropBox 一致）
// ---------------------------------------------------------------------------
function getCropBox(imgW, imgH, region) {
  if (region === 'left') return { x: 0, y: 0, w: Math.floor(imgW * 0.5), h: imgH };
  if (region === 'right') {
    const x = Math.floor(imgW * 0.5);
    return { x, y: 0, w: imgW - x, h: imgH };
  }
  const padInset = 0.018;
  const isRight = region === 'top-right' || region === 'bottom-right';
  const isBottom = region === 'bottom-left' || region === 'bottom-right';
  const x0 = Math.floor(imgW * (isRight ? 0.5 + padInset : 0.006));
  const x1 = Math.floor(imgW * (isRight ? 0.994 : 0.5 - padInset));
  const y0 = Math.floor(imgH * (isBottom ? 0.5 + padInset : 0.006));
  const y1 = Math.floor(imgH * (isBottom ? 0.994 : 0.5 - padInset));
  return { x: x0, y: y0, w: Math.max(16, x1 - x0), h: Math.max(16, y1 - y0) };
}

// ---------------------------------------------------------------------------
// 单张贴纸处理（复刻 processStickerRegion）
// ---------------------------------------------------------------------------
async function processStickerRegion(sheetAbsPath, region, extraWhiteBorderPx) {
  const base = sharp(sheetAbsPath);
  const meta = await base.metadata();
  const box = getCropBox(meta.width, meta.height, region);

  const targetScale = Math.min(1, 480 / Math.max(box.w, box.h));
  const workW = Math.round(box.w * targetScale);
  const workH = Math.round(box.h * targetScale);

  const { data, info } = await base
    .extract({ left: box.x, top: box.y, width: box.w, height: box.h })
    .resize(workW, workH)
    .ensureAlpha()
    .raw()
    .toBuffer({ resolveWithObject: true });
  // data: RGBA workW x workH
  const W = info.width;
  const H = info.height;

  // 背景色取角点像素。
  const bgR = data[0], bgG = data[1], bgB = data[2];
  const isBgLike = (idx, tolerance) => {
    const dr = data[idx] - bgR;
    const dg = data[idx + 1] - bgG;
    const db = data[idx + 2] - bgB;
    return Math.sqrt(dr * dr + dg * dg + db * db) <= tolerance;
  };

  // 4 边 BFS 泛洪背景。
  const visited = new Uint8Array(W * H);
  const bgMask = new Uint8Array(W * H);
  const queue = new Int32Array(W * H);
  let head = 0;
  let tail = 0;

  const enqueueIfBg = (x, y) => {
    const pos = y * W + x;
    if (visited[pos]) return;
    visited[pos] = 1;
    if (isBgLike(pos * 4, 24)) {
      bgMask[pos] = 1;
      queue[tail++] = pos;
    }
  };

  for (let x = 0; x < W; x++) { enqueueIfBg(x, 0); enqueueIfBg(x, H - 1); }
  for (let y = 0; y < H; y++) { enqueueIfBg(0, y); enqueueIfBg(W - 1, y); }

  while (head < tail) {
    const pos = queue[head++];
    const x = pos % W;
    const y = (pos - x) / W;
    if (x > 0) enqueueIfBg(x - 1, y);
    if (x < W - 1) enqueueIfBg(x + 1, y);
    if (y > 0) enqueueIfBg(x, y - 1);
    if (y < H - 1) enqueueIfBg(x, y + 1);
  }

  // 透明化 + 边缘羽化 + bbox。
  let minX = W, minY = H, maxX = -1, maxY = -1;
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const pos = y * W + x;
      const p4 = pos * 4;
      if (bgMask[pos]) { data[p4 + 3] = 0; continue; }
      const touchesBg =
        (x > 0 && bgMask[pos - 1]) ||
        (x < W - 1 && bgMask[pos + 1]) ||
        (y > 0 && bgMask[pos - W]) ||
        (y < H - 1 && bgMask[pos + W]);
      if (touchesBg && isBgLike(p4, 34)) data[p4 + 3] = 90;

      if (data[p4 + 3] > 20) {
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }

  if (maxX <= minX || maxY <= minY) {
    throw new Error(`贴纸主体为空: ${region}`);
  }

  // trim + 白色 die-cut 描边（alpha 圆盘膨胀）+ 主体叠加。
  const borderPad = extraWhiteBorderPx > 0 ? extraWhiteBorderPx + 8 : 10;
  const trimW = maxX - minX + 1;
  const trimH = maxY - minY + 1;
  const outW = trimW + borderPad * 2;
  const outH = trimH + borderPad * 2;

  const out = Buffer.alloc(outW * outH * 4, 0);

  // 白色层：主题 alpha 掩码膨胀 extraWhiteBorderPx。
  if (extraWhiteBorderPx > 0) {
    const silMask = new Uint8Array(trimW * trimH);
    for (let y = 0; y < trimH; y++) {
      for (let x = 0; x < trimW; x++) {
        silMask[y * trimW + x] = data[((y + minY) * W + (x + minX)) * 4 + 3] > 20 ? 1 : 0;
      }
    }
    const dilated = dilateMask(silMask, trimW, trimH, extraWhiteBorderPx);
    for (let y = 0; y < trimH; y++) {
      for (let x = 0; x < trimW; x++) {
        if (!dilated[y * trimW + x]) continue;
        const p4 = ((y + borderPad) * outW + (x + borderPad)) * 4;
        out[p4] = 255;
        out[p4 + 1] = 255;
        out[p4 + 2] = 255;
        out[p4 + 3] = 255;
      }
    }
  }

  // 主体叠加（含羽化 alpha）。
  for (let y = 0; y < trimH; y++) {
    for (let x = 0; x < trimW; x++) {
      const srcP = ((y + minY) * W + (x + minX)) * 4;
      const dstP = ((y + borderPad) * outW + (x + borderPad)) * 4;
      const alpha = data[srcP + 3];
      if (alpha === 0) continue;
      out[dstP] = data[srcP];
      out[dstP + 1] = data[srcP + 1];
      out[dstP + 2] = data[srcP + 2];
      out[dstP + 3] = alpha;
    }
  }

  // silhouettePath：下采样 ~116px → 阈值 32 → dilate 2 → 轮廓。
  const sampleMax = 116;
  const gridScale = Math.min(1, sampleMax / Math.max(outW, outH));
  const gw = Math.max(16, Math.round(outW * gridScale));
  const gh = Math.max(16, Math.round(outH * gridScale));
  const { data: gData } = await sharp(out, { raw: { width: outW, height: outH, channels: 4 } })
    .resize(gw, gh)
    .ensureAlpha()
    .raw()
    .toBuffer({ resolveWithObject: true });
  const rawMask = new Uint8Array(gw * gh);
  for (let i = 0; i < gw * gh; i++) rawMask[i] = gData[i * 4 + 3] > 32 ? 1 : 0;
  const dilated = dilateMask(rawMask, gw, gh, 2);
  const silhouettePath = extractSmoothContourPath(dilated, gw, gh, outW / gw);

  const pngBuffer = await sharp(out, { raw: { width: outW, height: outH, channels: 4 } })
    .png()
    .toBuffer();

  return { pngBuffer, width: outW, height: outH, silhouettePath };
}

// ---------------------------------------------------------------------------
// 主流程
// ---------------------------------------------------------------------------
const sheetCache = new Map();
function sheetPath(src) {
  // '/src/assets/images/xxx.jpg' → '<sourceRoot>/assets/images/xxx.jpg'
  return join(sourceRoot, src.replace(/^\/src\//, '/'));
}

mkdirSync(outDir, { recursive: true });
const metas = {};

for (const def of ACHIEVEMENTS) {
  const { src, region, extraWhiteBorderPx } = def.stickerArt;
  const abs = sheetPath(src);
  const result = await processStickerRegion(abs, region, extraWhiteBorderPx);
  const file = `${def.id}.png`;
  writeFileSync(join(outDir, file), result.pngBuffer);
  metas[def.id] = { asset: `assets/journal/stickers/${file}`, width: result.width, height: result.height, silhouettePath: result.silhouettePath };
  console.log(`${file}: ${result.width}x${result.height} path=${result.silhouettePath.length} chars`);
}

rmSync(join(here, '.sticker_build'), { recursive: true, force: true });

// 生成 Dart 常量文件（编译期元数据，运行时零 IO）。
const dartEntries = Object.entries(metas)
  .map(([id, m]) => {
    const path = m.silhouettePath.replaceAll("'", "\\'");
    return `  '${id}': JournalStickerAssetMeta(asset: '${m.asset}', width: ${m.width}, height: ${m.height}, silhouettePath: '${path}'),`;
  })
  .join('\n');

const dartFile = [
  "import 'package:flutter/foundation.dart';",
  '',
  '@immutable',
  'class JournalStickerAssetMeta {',
  '  const JournalStickerAssetMeta({',
  '    required this.asset,',
  '    required this.width,',
  '    required this.height,',
  '    required this.silhouettePath,',
  '  });',
  '',
  '  final String asset;',
  '  final int width;',
  '  final int height;',
  '  final String silhouettePath;',
  '}',
  '',
  '/// 24 成就贴纸的预烘焙元数据（由 tools/bake_journal_stickers.mjs 生成，勿手改）。',
  'const Map<String, JournalStickerAssetMeta> kJournalStickerAssets = <String, JournalStickerAssetMeta>{',
  dartEntries,
  '};',
  '',
].join('\n');

writeFileSync(outMetaDart, dartFile);
console.log(`\nbaked ${Object.keys(metas).length} stickers → ${outDir}`);
console.log(`meta dart → ${outMetaDart}`);