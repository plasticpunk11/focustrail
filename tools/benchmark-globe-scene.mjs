#!/usr/bin/env node
/**
 * 路线 C 单会话性能基准：一次 Chrome/页面加载，切换视口与图层变体，
 * 统计 rAF 帧时间、JS 堆、资源传输量与首帧/资源就绪时间。
 *
 * 用法：
 *   node tools/benchmark-globe-scene.mjs \
 *     [--url http://127.0.0.1:8765/] \
 *     [--out docs/globe-baseline/b3/perf/chrome.json] \
 *     [--seconds 5] [--viewports desktop_1440x900,mobile_390x844] \
 *     [--profile D:/Temp/globe-chrome-profile] [--no-warmup]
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
const hasFlag = (name) => args.includes(`--${name}`);
const baseUrl = getArg('url', 'http://127.0.0.1:8765/');
const outPath = path.resolve(
  REPO_ROOT,
  getArg('out', 'docs/globe-baseline/b3/perf/chrome.json'),
);
const seconds = Number(getArg('seconds', '5'));
const profileDir = getArg('profile', '');
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const viewportNames = getArg('viewports', 'desktop_1440x900,mobile_390x844')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const variantNames = getArg(
  'variants',
  'default,noPost,noBloom,noVignette,noB3,noClouds,noAurora',
)
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const VIEWPORTS = {
  desktop_1440x900: { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
  mobile_390x844: { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
};
for (const n of viewportNames) {
  if (!VIEWPORTS[n]) {
    console.error(`unknown viewport: ${n}`);
    process.exit(2);
  }
}

const defaultParams = {};
for (const [k, v] of Object.entries(GLOBE_PRESETS.default)) {
  if (k === 'label' || k === 'refKey' || k === 'refSun' || k === 'time') continue;
  defaultParams[k] = v;
}
Object.assign(defaultParams, { stars: 1, meteors: 1, borders: 1, dust: 1, space: 1 });

function buildUrl(params) {
  const u = new URL(baseUrl);
  for (const [k, v] of Object.entries(params)) u.searchParams.set(k, String(v));
  return u.toString();
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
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
  ...(profileDir ? { userDataDir: profileDir } : {}),
});

async function openPage(url) {
  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(180000);
  let ready = false;
  let firstFrame = false;
  let firstFrameMs = null;
  let setupError = null;
  page.on('console', (m) => {
    const text = m.text();
    if (text.includes('[globe-timing]')) {
      console.log('[console]', text);
      if (text.includes('"ready":true')) ready = true;
      if (text.includes('"event":"first-frame"')) {
        firstFrame = true;
        const match = text.match(/"ms":(\d+)/);
        if (match) firstFrameMs = Number(match[1]);
      }
      if (text.includes('setup error')) setupError = text;
    }
    if (text.includes('flutter_scene') || text.includes('FLUTTER_SCENE')) {
      console.log('[profile]', text);
    }
    if (m.type() === 'error') console.error('[browser]', text);
  });
  page.on('pageerror', (e) => console.error('[pageerror]', e.message));
  const startedAt = Date.now();
  await page.goto(url, { waitUntil: 'domcontentloaded' });
  const deadline = Date.now() + 180000;
  while (!(ready && firstFrame) && !setupError && Date.now() < deadline) {
    await sleep(250);
  }
  if (setupError) throw new Error(setupError);
  if (!ready || !firstFrame) throw new Error('page did not become ready in 180s');
  return { page, readyMs: Date.now() - startedAt, firstFrameMs };
}

const result = {
  generatedAt: new Date().toISOString(),
  url: baseUrl,
  query: new URL(buildUrl(defaultParams)).searchParams.toString(),
  seconds,
  profile: profileDir || null,
  viewports: {},
};

try {
  if (!hasFlag('no-warmup')) {
    const { page: warmPage, readyMs } = await openPage(buildUrl(defaultParams));
    console.log(`[warmup] ${readyMs} ms`);
    await sleep(1500);
    await warmPage.close();
  }

  const { page, readyMs, firstFrameMs } = await openPage(buildUrl(defaultParams));
  console.log(`[load] ready=${readyMs}ms firstFrame=${firstFrameMs}ms`);

  const info = await page.evaluate(() => {
    const c = document.createElement('canvas');
    const gl = c.getContext('webgl2') || c.getContext('webgl');
    let renderer = null;
    if (gl) {
      const ext = gl.getExtension('WEBGL_debug_renderer_info');
      renderer = ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
    }
    const res = performance.getEntriesByType('resource');
    const byType = {};
    let transferBytes = 0;
    let decodedBytes = 0;
    const largest = [];
    for (const e of res) {
      const ext = e.name.split('?')[0].split('.').pop() || 'other';
      const key = ext.length > 8 ? 'other' : ext;
      byType[key] = (byType[key] || 0) + (e.transferSize || 0);
      transferBytes += e.transferSize || 0;
      decodedBytes += e.decodedBodySize || 0;
      largest.push({ name: e.name.split('/').slice(-2).join('/'), transfer: e.transferSize || 0 });
    }
    largest.sort((a, b) => b.transfer - a.transfer);
    return {
      webgl2: !!gl,
      renderer,
      devicePixelRatio: window.devicePixelRatio,
      canvas: Array.from(document.querySelectorAll('canvas')).map((el) => ({
        w: el.width,
        h: el.height,
      })),
      resources: {
        count: res.length,
        transferBytes,
        decodedBytes,
        byType,
        largest: largest.slice(0, 12),
      },
    };
  });

  async function measureRaf() {
    return page.evaluate(
      (seconds) =>
        new Promise((resolve) => {
          const stamps = [];
          const start = performance.now();
          const end = start + seconds * 1000;
          let prev = null;
          function tick(now) {
            if (prev !== null) stamps.push(now - prev);
            prev = now;
            if (now < end) {
              requestAnimationFrame(tick);
            } else {
              const sorted = [...stamps].sort((a, b) => a - b);
              const pick = (q) => sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * q))];
              const sum = stamps.reduce((a, b) => a + b, 0);
              resolve({
                count: stamps.length,
                avgMs: stamps.length ? sum / stamps.length : 0,
                p50Ms: pick(0.5),
                p95Ms: pick(0.95),
                p99Ms: pick(0.99),
                maxMs: sorted[sorted.length - 1],
                over16_7: stamps.filter((x) => x > 16.7).length,
                over33_3: stamps.filter((x) => x > 33.3).length,
              });
            }
          }
          requestAnimationFrame(tick);
        }),
      seconds,
    );
  }

  // B6：逐项关层，用来把帧时间尖峰归因到具体 pass/图层。
  const ALL_VARIANTS = {
    default: {},
    noPost: { bloom: 0, vignette: 0 },
    noBloom: { bloom: 0 },
    noVignette: { vignette: 0 },
    noB3: { stars: 0, meteors: 0, borders: 0, rings: 0, dust: 0 },
    noClouds: { clouds: 0 },
    noAurora: { aurora: 0 },
    noSpace: { space: 0 },
  };
  const variants = {};
  for (const name of variantNames) {
    if (!ALL_VARIANTS[name]) {
      console.error(`unknown variant: ${name}`);
      process.exit(2);
    }
    variants[name] = ALL_VARIANTS[name];
  }

  for (const vpName of viewportNames) {
    const vp = VIEWPORTS[vpName];
    await page.setViewport({ ...vp, deviceScaleFactor: 1 });
    // 移动视口仿真会触发 Chrome 重载页面，`window.__globePoc` 会重建；
    // 这里等它重新就绪再切状态（与 capture-globe-batch 同口径）。
    await page.waitForFunction(
      () => window.__globePoc && window.__globePoc.ready === true,
      { timeout: 180000, polling: 250 },
    );
    const entry = {
      viewport: vp,
      readyMs,
      firstFrameMs,
      info,
      variants: {},
    };
    for (const [variantName, overrides] of Object.entries(variants)) {
      const params = { ...defaultParams, ...overrides };
      await page.evaluate((p) => window.__globePoc.apply(p), params);
      await sleep(1200);
      const raf = await measureRaf();
      const memory = await page.evaluate(() =>
        performance.memory
          ? {
              usedJSHeapSize: performance.memory.usedJSHeapSize,
              totalJSHeapSize: performance.memory.totalJSHeapSize,
              jsHeapSizeLimit: performance.memory.jsHeapSizeLimit,
            }
          : null,
      );
      entry.variants[variantName] = { raf, memory };
      console.log(
        `[${vpName}/${variantName}] avg=${raf.avgMs.toFixed(2)} p50=${raf.p50Ms.toFixed(2)} p95=${raf.p95Ms.toFixed(2)} p99=${raf.p99Ms.toFixed(2)} max=${raf.maxMs.toFixed(2)} count=${raf.count}`,
      );
    }
    result.viewports[vpName] = entry;
  }

  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, JSON.stringify(result, null, 2));
  console.log(`[done] ${outPath}`);
} finally {
  await browser.close();
}
