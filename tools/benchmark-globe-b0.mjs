#!/usr/bin/env node
/**
 * B0 性能基线：Chrome（硬件 GPU）跑 Flutter Web POC，记录首帧、rAF 帧间隔、
 * Flutter FrameTiming（build/raster/total）、JS 堆、资源体积与每层 paint 耗时。
 *
 * 用法：
 *   node tools/benchmark-globe-b0.mjs \
 *     [--url http://127.0.0.1:8765/] \
 *     [--out docs/globe-baseline/b0/perf] \
 *     [--seconds 5] \
 *     [--query "lat=26&lon=74&dist=3.68&sun=34&sunLat=16&timing=1&benchmark=1"]
 */
import fs from 'node:fs';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b0/perf'));
const seconds = Number(getArg('seconds', '5'));
const query = getArg('query', 'lat=26&lon=74&dist=3.68&sun=34&sunLat=16&timing=1&benchmark=1');
const needed = getArg('needed', 'earth_day_,earth_night_,earth_normal_2k,earth_data_2k,earth_dark_2k,cloud_2k,noise_1k')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const port = Number(getArg('port', '8765'));
let url = getArg('url', '');
let server = null;

if (!url) {
  server = spawn(process.execPath, [
    path.join(REPO_ROOT, 'tools/serve-static.mjs'),
    '--root', path.join(REPO_ROOT, 'focustrail_flutter/build/web'),
    '--port', String(port),
  ], { stdio: ['ignore', 'pipe', 'pipe'] });
  await new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('static server start timeout')), 10000);
    server.stdout.on('data', (d) => {
      if (String(d).includes('serving')) { clearTimeout(timer); resolve(); }
    });
    server.on('exit', (code) => reject(new Error(`static server exited ${code}`)));
  });
  url = `http://127.0.0.1:${port}/`;
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });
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
    '--enable-precise-memory-info',
    '--no-proxy-server',
    '--window-size=1440,900',
  ],
});

function stats(values) {
  if (!values.length) return { count: 0 };
  const sorted = [...values].sort((a, b) => a - b);
  const avg = values.reduce((a, b) => a + b, 0) / values.length;
  const pct = (p) => sorted[Math.round((sorted.length - 1) * p)];
  return {
    count: values.length,
    avgMs: Number(avg.toFixed(3)),
    p50Ms: Number(pct(0.5).toFixed(3)),
    p95Ms: Number(pct(0.95).toFixed(3)),
    p99Ms: Number(pct(0.99).toFixed(3)),
    maxMs: Number(sorted[sorted.length - 1].toFixed(3)),
    over16_7: values.filter((v) => v > 16.7).length,
    over33_3: values.filter((v) => v > 33.3).length,
  };
}

const VIEWPORTS = [
  { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
  { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
];

const result = {
  generatedAt: new Date().toISOString(),
  url,
  query,
  seconds,
  viewports: {},
};

try {
  for (const vp of VIEWPORTS) {
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(180000);
    const consoleLines = [];
    page.on('console', (m) => {
      const text = m.text();
      if (text.includes('[globe-timing]') || text.includes('[globe-frame-timing]')) {
        consoleLines.push(text);
      }
    });
    page.on('pageerror', (e) => console.error('[pageerror]', e.message));
    await page.setViewport({ width: vp.width, height: vp.height, deviceScaleFactor: 1, isMobile: vp.isMobile });
    await page.evaluateOnNewDocument(() => {
      window.__firstFrameMs = null;
      window.addEventListener('flutter-first-frame', () => {
        if (window.__firstFrameMs == null) window.__firstFrameMs = performance.now();
      });
      window.__raf = { frames: [], last: 0, active: false };
      const loop = (t) => {
        if (window.__raf.active) {
          if (window.__raf.last) window.__raf.frames.push(t - window.__raf.last);
          window.__raf.last = t;
        }
        requestAnimationFrame(loop);
      };
      requestAnimationFrame(loop);
    });
    const client = await page.createCDPSession();
    await client.send('Performance.enable');
    const before = await client.send('Performance.getMetrics');
    const target = `${url}?${query}`;
    const navStart = Date.now();
    await page.goto(target, { waitUntil: 'domcontentloaded' });
    await page.waitForFunction(
      (required) => {
        const names = performance.getEntriesByType('resource').map((e) => e.name);
        return required.every((n) => names.some((u) => u.includes(n)));
      },
      { timeout: 180000, polling: 500 },
      needed
    );
    await sleep(2500);
    const assetsReadyMs = Date.now() - navStart;
    const info = await page.evaluate(() => {
      const c = document.createElement('canvas');
      const gl = c.getContext('webgl2');
      const ext = gl?.getExtension('WEBGL_debug_renderer_info');
      return {
        webgl2: !!gl,
        renderer: gl ? (ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER)) : 'n/a',
        vendor: gl ? (ext ? gl.getParameter(ext.UNMASKED_VENDOR_WEBGL) : gl.getParameter(gl.VENDOR)) : 'n/a',
        devicePixelRatio: window.devicePixelRatio,
        firstFrameMs: window.__firstFrameMs,
        canvas: Array.from(document.querySelectorAll('canvas')).map((c) => ({ w: c.width, h: c.height })),
      };
    });
    await page.evaluate(() => {
      window.__raf.frames = [];
      window.__raf.last = 0;
      window.__raf.active = true;
    });
    await sleep(seconds * 1000);
    const raf = await page.evaluate(() => {
      window.__raf.active = false;
      const frames = window.__raf.frames.slice();
      const mem = performance.memory ? {
        usedJSHeapSize: performance.memory.usedJSHeapSize,
        totalJSHeapSize: performance.memory.totalJSHeapSize,
        jsHeapSizeLimit: performance.memory.jsHeapSizeLimit,
      } : null;
      const resources = performance.getEntriesByType('resource');
      const byType = {};
      let transfer = 0, decoded = 0;
      for (const r of resources) {
        transfer += r.transferSize || 0;
        decoded += r.decodedBodySize || 0;
        const ext = (r.name.split('?')[0].split('.').pop() || 'other').toLowerCase();
        byType[ext] = (byType[ext] || 0) + (r.transferSize || 0);
      }
      const largest = resources
        .map((r) => ({ name: r.name.split('/').slice(-2).join('/'), transfer: r.transferSize || 0, decoded: r.decodedBodySize || 0 }))
        .sort((a, b) => b.transfer - a.transfer)
        .slice(0, 12);
      return { frames, mem, resources: { count: resources.length, transferBytes: transfer, decodedBytes: decoded, byType, largest } };
    });
    const after = await client.send('Performance.getMetrics');
    const metricMap = (m) => Object.fromEntries(m.metrics.map((x) => [x.name, x.value]));
    const m0 = metricMap(before);
    const m1 = metricMap(after);
    const delta = {};
    for (const k of Object.keys(m1)) {
      if (typeof m1[k] === 'number' && typeof m0[k] === 'number') delta[k] = m1[k] - m0[k];
    }
    const timings = consoleLines
      .filter((l) => l.includes('[globe-frame-timing]'))
      .map((l) => { try { return JSON.parse(l.slice(l.indexOf('{'))); } catch { return null; } })
      .filter(Boolean);
    const layerTimings = consoleLines
      .filter((l) => l.includes('[globe-timing]'))
      .map((l) => { try { return JSON.parse(l.slice(l.indexOf('{'))); } catch { return null; } })
      .filter(Boolean);
    result.viewports[vp.tag] = {
      viewport: vp,
      assetsReadyMs,
      info,
      raf: stats(raf.frames),
      memory: raf.mem,
      resources: raf.resources,
      cdpMetricsDelta: delta,
      frameTimings: timings,
      layerTimings,
    };
    console.log(JSON.stringify({ viewport: vp.tag, assetsReadyMs, firstFrameMs: info.firstFrameMs, raf: result.viewports[vp.tag].raf, memory: raf.mem, frameTimings: timings.slice(-1), layerTimings: layerTimings.slice(-1) }, null, 2));
    await page.close();
  }
  fs.writeFileSync(path.join(outDir, 'chrome.json'), `${JSON.stringify(result, null, 2)}\n`);
  console.log(`wrote ${path.join(outDir, 'chrome.json')}`);
} finally {
  await browser.close();
  if (server) server.kill();
}
