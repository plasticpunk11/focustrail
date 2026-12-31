#!/usr/bin/env node
/**
 * A0/A6 同参帧指标（Node 版，与 tools/globe_compare_metrics.py 同口径）。
 *
 * 环境无 Pillow 时用 Chrome canvas 解码 PNG 并计算圆盘内亮度/饱和度/p95 与对拍差分。
 *
 * 用法：
 *   node tools/globe_compare_metrics.mjs \
 *     --ref docs/globe-baseline/hw-v2/global_desktop_1440x900.png \
 *     --cur docs/globe-baseline/a6/poc/global_desktop_1440x900.png \
 *     --viewport desktop --state global \
 *     [--roi 520,330,400,240] \
 *     --json-out docs/globe-baseline/a6/metrics/global_desktop_1440x900.json
 *
 * `--roi x,y,w,h` 把统计限制在矩形内（与地球盘取交集），用于逐层取色；
 * 不传时保持旧的整盘口径。
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(path.join(REPO_ROOT, 'package.json'));
const puppeteer = require('puppeteer-core');

const FOV_DEG = 40.0;
const DEFAULT_DIST = 3.68;
const STATE_DISTANCE = {
  global: 3.68,
  terminator: 3.05,
  aurora: 2.38,
  nightCities: 2.22,
  ringHorizon: 4.35,
};
const VIEWPORTS = { desktop: [1440, 900], mobile: [390, 844] };

function arg(name, fallback) {
  const i = process.argv.indexOf(`--${name}`);
  return i >= 0 && process.argv[i + 1] && !process.argv[i + 1].startsWith('--')
    ? process.argv[i + 1]
    : fallback;
}

function screenRadius(height, distance = DEFAULT_DIST) {
  const alpha = Math.asin(1.0 / distance);
  return (height / 2.0) * Math.tan(alpha) / Math.tan((FOV_DEG * Math.PI) / 180 / 2);
}

function percentile(sorted, p) {
  if (sorted.length === 0) return 0;
  const idx = Math.min(sorted.length - 1, Math.max(0, Math.round(p * (sorted.length - 1))));
  return sorted[idx];
}

function parseRoi(raw) {
  if (!raw) return null;
  const parts = raw.split(',').map((v) => Number(v));
  if (parts.length !== 4 || parts.some((v) => !Number.isFinite(v))) {
    throw new Error(`invalid --roi "${raw}", expected x,y,w,h`);
  }
  const [x, y, w, h] = parts;
  if (w <= 0 || h <= 0) throw new Error(`invalid --roi size ${w}x${h}`);
  return { x, y, w, h };
}

function inRoi(roi, x, y) {
  return (
    roi == null ||
    (x >= roi.x && x < roi.x + roi.w && y >= roi.y && y < roi.y + roi.h)
  );
}

async function loadPixels(browser, file) {
  const page = await browser.newPage();
  try {
    const dataUrl = 'data:image/png;base64,' + fs.readFileSync(file).toString('base64');
    return await page.evaluate(async (src) => {
      const img = new Image();
      await new Promise((resolve, reject) => {
        img.onload = resolve;
        img.onerror = () => reject(new Error('image decode failed'));
        img.src = src;
      });
      const c = document.createElement('canvas');
      c.width = img.naturalWidth;
      c.height = img.naturalHeight;
      const ctx = c.getContext('2d');
      ctx.drawImage(img, 0, 0);
      const d = ctx.getImageData(0, 0, c.width, c.height).data;
      const out = new Float64Array(c.width * c.height * 3);
      for (let i = 0, o = 0; i < d.length; i += 4, o += 3) {
        out[o] = d[i] / 255;
        out[o + 1] = d[i + 1] / 255;
        out[o + 2] = d[i + 2] / 255;
      }
      return { data: Array.from(out), width: c.width, height: c.height };
    }, dataUrl);
  } finally {
    await page.close();
  }
}

function stats(img, viewport, distance, roi) {
  const { data, width: w, height: h } = img;
  const cx = w / 2.0, cy = h / 2.0;
  const radius = screenRadius(h, distance);
  const r2 = radius * radius;
  const luma = [];
  const sats = [];
  let innerSum = 0, innerN = 0, outerSum = 0, outerN = 0;
  let rSum = [0, 0, 0];
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (!inRoi(roi, x, y)) continue;
      const dx = x - cx, dy = y - cy;
      if (dx * dx + dy * dy > r2) continue;
      const o = (y * w + x) * 3;
      const r = data[o], g = data[o + 1], b = data[o + 2];
      const l = 0.2126 * r + 0.7152 * g + 0.0722 * b;
      luma.push(l);
      const mx = Math.max(r, g, b), mn = Math.min(r, g, b);
      sats.push(mx > 1e-6 ? (mx - mn) / mx : 0);
      rSum[0] += r; rSum[1] += g; rSum[2] += b;
      const rr = Math.sqrt(dx * dx + dy * dy) / Math.max(radius, 1e-6);
      if (rr <= 0.55) { innerSum += l; innerN++; } else { outerSum += l; outerN++; }
    }
  }
  luma.sort((a, b) => a - b);
  const n = luma.length;
  if (n === 0) {
    throw new Error(`ROI ${JSON.stringify(roi)} has no pixels inside the disc`);
  }
  return {
    width: w,
    height: h,
    center: [cx, cy],
    radius,
    disc_pixels: n,
    roi,
    mean_rgb: rSum.map((v) => v / n),
    mean_luma: luma.reduce((a, b) => a + b, 0) / n,
    mean_sat: sats.reduce((a, b) => a + b, 0) / n,
    p05_luma: percentile(luma, 0.05),
    p50_luma: percentile(luma, 0.5),
    p95_luma: percentile(luma, 0.95),
    dark_frac_lt_0_08: luma.filter((v) => v < 0.08).length / n,
    bright_frac_gt_0_9: luma.filter((v) => v > 0.9).length / n,
    inner_luma_r_le_0_55: innerN ? innerSum / innerN : null,
    outer_luma_r_gt_0_55: outerN ? outerSum / outerN : null,
  };
}

async function compare(ref, cur, distance, roi) {
  if (ref.width !== cur.width || ref.height !== cur.height) {
    return { aligned: false, reason: `size mismatch ${ref.width}x${ref.height} vs ${cur.width}x${cur.height}` };
  }
  const w = ref.width, h = ref.height;
  const radius = screenRadius(h, distance);
  const r2 = radius * radius;
  const la = [], lb = [];
  let sumAbsRgb = 0, cnt = 0;
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (!inRoi(roi, x, y)) continue;
      const dx = x - w / 2, dy = y - h / 2;
      if (dx * dx + dy * dy > r2) continue;
      const o = (y * w + x) * 3;
      for (let k = 0; k < 3; k++) sumAbsRgb += Math.abs(ref.data[o + k] - cur.data[o + k]);
      la.push(0.2126 * ref.data[o] + 0.7152 * ref.data[o + 1] + 0.0722 * ref.data[o + 2]);
      lb.push(0.2126 * cur.data[o] + 0.7152 * cur.data[o + 1] + 0.0722 * cur.data[o + 2]);
      cnt++;
    }
  }
  if (cnt === 0) {
    return { aligned: false, reason: `ROI ${JSON.stringify(roi)} has no pixels` };
  }
  const meanAbsLuma = la.reduce((a, b, i) => a + Math.abs(b - lb[i]), 0) / cnt;
  const ma = la.reduce((a, b) => a + b, 0) / cnt;
  const mb = lb.reduce((a, b) => a + b, 0) / cnt;
  let cov = 0, va = 0, vb = 0;
  for (let i = 0; i < la.length; i++) {
    cov += (la[i] - ma) * (lb[i] - mb);
    va += (la[i] - ma) ** 2;
    vb += (lb[i] - mb) ** 2;
  }
  const corr = va > 0 && vb > 0 ? cov / Math.sqrt(va * vb) : null;
  return {
    aligned: true,
    mean_abs_rgb_diff: sumAbsRgb / (cnt * 3),
    mean_abs_luma_diff: meanAbsLuma,
    luma_corr: corr,
  };
}

const refPath = path.resolve(REPO_ROOT, arg('ref', ''));
const curPath = path.resolve(REPO_ROOT, arg('cur', ''));
const viewport = arg('viewport', 'desktop');
const state = arg('state', 'global');
const distance = parseFloat(arg('dist', String(STATE_DISTANCE[state] ?? DEFAULT_DIST)));
const roi = parseRoi(arg('roi', ''));
const jsonOut = arg('json-out', '');

const browser = await puppeteer.launch({
  executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  headless: true,
  args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage', '--no-proxy-server'],
});
try {
  const [refImg, curImg] = await Promise.all([
    loadPixels(browser, refPath),
    loadPixels(browser, curPath),
  ]);
  const out = {
    viewport,
    state,
    distance,
    roi,
    ref: stats(refImg, viewport, distance, roi),
    cur: stats(curImg, viewport, distance, roi),
    compare: await compare(refImg, curImg, distance, roi),
  };
  const text = JSON.stringify(out, null, 2);
  if (jsonOut) {
    fs.mkdirSync(path.dirname(jsonOut), { recursive: true });
    fs.writeFileSync(jsonOut, text + '\n', 'utf8');
  }
  console.log(text);
} finally {
  await browser.close();
}
