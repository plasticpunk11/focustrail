#!/usr/bin/env node
/**
 * A6 Web 走查（CanvasKit 默认）：进入探索页 → 缩到全球 → 切昼夜 → 回平面，
 * 全程收集 console error / pageerror / 失败请求，并落盘关键帧。
 * 用法：node tools/a6-web-walkthrough.mjs [url] [outDir]
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(path.join(REPO_ROOT, 'package.json'));
const puppeteer = require('puppeteer-core');

const baseUrl = process.argv[2] ?? 'http://127.0.0.1:8427/';
const outDir = path.resolve(REPO_ROOT, process.argv[3] ?? 'docs/globe-baseline/a6/web');
fs.mkdirSync(outDir, { recursive: true });

const browser = await puppeteer.launch({
  executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  headless: true,
  args: [
    '--no-sandbox',
    '--disable-setuid-sandbox',
    '--disable-dev-shm-usage',
    '--use-gl=angle',
    '--use-angle=swiftshader',
    '--enable-webgl',
    '--ignore-gpu-blocklist',
    '--no-proxy-server',
  ],
});

const errors = [];
const page = await browser.newPage();
page.on('console', (m) => {
  if (m.type() === 'error') errors.push(`[console.error] ${m.text()}`);
});
page.on('pageerror', (e) => errors.push(`[pageerror] ${e.message}`));
page.on('requestfailed', (r) =>
  errors.push(`[requestfailed] ${r.url()} ${r.failure()?.errorText ?? ''}`),
);

await page.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
await new Promise((r) => setTimeout(r, 5000));
// 引导页可能多页：反复点右上角「跳过」直到进入主页，再兜底连点主按钮。
for (let i = 0; i < 8; i++) {
  await page.mouse.click(1350, 40).catch(() => {});
  await new Promise((r) => setTimeout(r, 700));
  const done = await page.evaluate(() => document.querySelectorAll('canvas').length > 0 || document.querySelectorAll('flt-glass-view').length > 0);
  if (done) break;
}
for (let i = 0; i < 6; i++) {
  await page.mouse.click(1300, 800).catch(() => {});
  await new Promise((r) => setTimeout(r, 900));
  const done = await page.evaluate(() => document.querySelectorAll('canvas').length > 0);
  if (done) break;
}
await new Promise((r) => setTimeout(r, 1200));
await page.goto(`${baseUrl}#/explore`, { waitUntil: 'domcontentloaded' });
await new Promise((r) => setTimeout(r, 9000));
await page.screenshot({ path: path.join(outDir, 'flat.png') });

// 滚轮持续缩小进入地球。
await page.mouse.move(720, 450);
for (let i = 0; i < 7; i++) {
  await page.mouse.wheel({ deltaY: 500 });
  await new Promise((r) => setTimeout(r, 300));
}
await new Promise((r) => setTimeout(r, 2800));
await page.screenshot({ path: path.join(outDir, 'globe-fusion.png') });

// 切夜间。
await page.mouse.click(630, 76).catch(() => {});
await new Promise((r) => setTimeout(r, 2400));
await page.screenshot({ path: path.join(outDir, 'globe-night.png') });

// 回到全球按钮（右下）。
await page.mouse.click(1330, 800).catch(() => {});
await new Promise((r) => setTimeout(r, 1800));
await page.screenshot({ path: path.join(outDir, 'globe-reset.png') });

const summary = await page.evaluate(() => ({
  canvases: document.querySelectorAll('canvas').length,
  maplibre: document.querySelectorAll('.maplibregl-map').length,
  webgl: (() => {
    const c = document.createElement('canvas');
    return !!(c.getContext('webgl2') || c.getContext('webgl'));
  })(),
}));

await browser.close();

const report = { errors, summary, outDir };
fs.writeFileSync(path.join(outDir, 'walkthrough.json'), JSON.stringify(report, null, 2));
console.log(JSON.stringify(report, null, 2));
