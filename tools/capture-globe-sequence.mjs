#!/usr/bin/env node
/**
 * 路线 C 实时序列走查：加载一次页面，按固定间隔连拍，检查极光/云/大气是否
 * 出现闪烁、漏帘或跳变。
 *
 * 用法：
 *   node tools/capture-globe-sequence.mjs \
 *     [--url http://127.0.0.1:8765/] \
 *     [--out docs/globe-baseline/b2/sequence] \
 *     [--state auroraCloseup] \
 *     [--viewport desktop_1440x900] \
 *     [--seconds 10] [--interval 1000] [--wait 4000]
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { GLOBE_PRESETS } from './globe-presets.mjs';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const baseUrl = getArg('url', 'http://127.0.0.1:8765/');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b2/sequence'));
const stateName = getArg('state', 'auroraCloseup');
const viewportName = getArg('viewport', 'desktop_1440x900');
const seconds = Number(getArg('seconds', '10'));
const intervalMs = Number(getArg('interval', '1000'));
const waitMs = Number(getArg('wait', '4000'));
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const preset = GLOBE_PRESETS[stateName];
if (!preset) {
  console.error(`unknown preset: ${stateName}`);
  process.exit(2);
}
const VIEWPORTS = {
  desktop_1440x900: { width: 1440, height: 900, isMobile: false },
  mobile_390x844: { width: 390, height: 844, isMobile: true },
};
const vp = VIEWPORTS[viewportName];
if (!vp) {
  console.error(`unknown viewport: ${viewportName}`);
  process.exit(2);
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function buildUrl() {
  const u = new URL(baseUrl);
  for (const [k, v] of Object.entries(preset)) {
    if (k === 'label' || k === 'refKey' || k === 'refSun' || k === 'time' || k === 'frozen') continue;
    u.searchParams.set(k, String(v));
  }
  return u.toString();
}

const browser = await puppeteer.launch({
  executablePath: chromePath,
  headless: true,
  args: [
    '--no-sandbox',
    '--disable-setuid-sandbox',
    '--disable-dev-shm-usage',
    '--enable-gpu',
    '--ignore-gpu-blocklist',
    '--use-angle=d3d11',
    '--enable-webgl',
    '--no-proxy-server',
    '--window-size=1440,900',
  ],
});

try {
  // 新 Chrome 配置下首个页面可能长时间黑屏（见 capture-globe-spike.mjs 注释）。
  {
    const warmPage = await browser.newPage();
    warmPage.setDefaultNavigationTimeout(180000);
    let warmReady = false;
    warmPage.on('console', (m) => {
      if (m.text().includes('"ready":true')) warmReady = true;
    });
    await warmPage.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
    await warmPage.goto(buildUrl(), { waitUntil: 'domcontentloaded' });
    const warmDeadline = Date.now() + 180000;
    while (!warmReady && Date.now() < warmDeadline) await sleep(500);
    await sleep(4000);
    await warmPage.close();
  }

  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(180000);
  let ready = false;
  let setupError = null;
  page.on('console', (m) => {
    const text = m.text();
    if (text.includes('[globe-timing]')) {
      if (text.includes('"ready":true')) ready = true;
      if (text.includes('setup error')) setupError = text;
    }
    if (m.type() === 'error') console.error('[browser]', text);
  });
  page.on('pageerror', (e) => console.error('[pageerror]', e.message));
  await page.setViewport({ ...vp, deviceScaleFactor: 1 });
  const url = buildUrl();
  await page.goto(url, { waitUntil: 'domcontentloaded' });
  const deadline = Date.now() + 180000;
  while (!ready && !setupError && Date.now() < deadline) await sleep(500);
  if (setupError) throw new Error(setupError);
  if (!ready) throw new Error('SceneView did not become ready in 180s');
  await sleep(waitMs);
  for (let attempt = 0; attempt < 3; attempt++) {
    const probe = await page.screenshot({ type: 'png' });
    if (probe.length >= 20000) break;
    ready = false;
    setupError = null;
    await page.reload({ waitUntil: 'domcontentloaded' });
    const retryDeadline = Date.now() + 180000;
    while (!ready && !setupError && Date.now() < retryDeadline) await sleep(500);
    if (setupError) throw new Error(setupError);
    await sleep(waitMs);
  }

  const frameCount = Math.max(2, Math.floor((seconds * 1000) / intervalMs) + 1);
  const frames = [];
  const timestamps = [];
  const startAt = Date.now();
  for (let i = 0; i < frameCount; i++) {
    const t0 = Date.now();
    const buf = await page.screenshot({ type: 'png' });
    const file = path.join(outDir, `${stateName}_${viewportName}_seq_${String(i).padStart(2, '0')}.png`);
    fs.writeFileSync(file, buf);
    frames.push(buf.toString('base64'));
    timestamps.push({ index: i, elapsedMs: t0 - startAt, file: path.basename(file) });
    if (i < frameCount - 1) await sleep(Math.max(0, intervalMs - (Date.now() - t0)));
  }

  const metrics = await page.evaluate(async (encoded) => {
    const decode = async (src) => {
      const img = new Image();
      await new Promise((resolve, reject) => {
        img.onload = resolve;
        img.onerror = () => reject(new Error('decode failed'));
        img.src = `data:image/png;base64,${src}`;
      });
      const c = document.createElement('canvas');
      c.width = img.naturalWidth;
      c.height = img.naturalHeight;
      const ctx = c.getContext('2d');
      ctx.drawImage(img, 0, 0);
      const d = ctx.getImageData(0, 0, c.width, c.height).data;
      const luma = new Float32Array(c.width * c.height);
      for (let i = 0, j = 0; i < d.length; i += 4, j++) {
        luma[j] = (0.2126 * d[i] + 0.7152 * d[i + 1] + 0.0722 * d[i + 2]) / 255;
      }
      return { luma, width: c.width, height: c.height };
    };
    const imgs = [];
    for (const src of encoded) imgs.push(await decode(src));
    const pairs = [];
    for (let i = 1; i < imgs.length; i++) {
      const a = imgs[i - 1].luma;
      const b = imgs[i].luma;
      let sum = 0;
      let max = 0;
      let over02 = 0;
      for (let j = 0; j < a.length; j++) {
        const d = Math.abs(a[j] - b[j]);
        sum += d;
        if (d > max) max = d;
        if (d > 0.2) over02++;
      }
      pairs.push({
        from: i - 1,
        to: i,
        meanAbsLumaDiff: Number((sum / a.length).toFixed(5)),
        maxAbsLumaDiff: Number(max.toFixed(4)),
        pixelsOver02Frac: Number((over02 / a.length).toFixed(5)),
      });
    }
    return {
      width: imgs[0]?.width ?? 0,
      height: imgs[0]?.height ?? 0,
      pairs,
      maxMeanAbsLumaDiff: Math.max(0, ...pairs.map((p) => p.meanAbsLumaDiff)),
      maxPixelsOver02Frac: Math.max(0, ...pairs.map((p) => p.pixelsOver02Frac)),
    };
  }, frames);

  const result = {
    generatedAt: new Date().toISOString(),
    url,
    state: stateName,
    viewport: viewportName,
    intervalMs,
    frames: timestamps,
    metrics,
  };
  fs.writeFileSync(path.join(outDir, `sequence_${viewportName}.json`), `${JSON.stringify(result, null, 2)}\n`);
  console.log(JSON.stringify(result, null, 2));
} finally {
  await browser.close();
}
