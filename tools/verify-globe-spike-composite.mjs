#!/usr/bin/env node
/**
 * B0.5 合成/手势验证：真实 MapLibre GL JS 地图 + flutter_scene SceneView + Flutter 覆盖层/Pin。
 *
 * 用法：
 *   node tools/verify-globe-spike-composite.mjs \
 *     [--url http://127.0.0.1:8766/] \
 *     [--out docs/globe-baseline/b0.5/composite/verification.json]
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const baseUrl = getArg('url', 'http://127.0.0.1:8766/');
const outFile = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b0.5/composite/verification.json'));
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const SCENARIOS = [
  {
    name: 'maplibre_globe_interactive',
    query: 'maplibre=1&space=0&globeOpacity=1&globeInteractive=1&composite=1',
    expectMapDrag: false,
  },
  {
    name: 'maplibre_handoff_to_map',
    query: 'maplibre=1&space=0&globeOpacity=0&globeInteractive=0&composite=1',
    expectMapDrag: true,
  },
  {
    name: 'maplibre_blend',
    query: 'maplibre=1&space=0&globeOpacity=0.5&globeInteractive=1&composite=1',
    expectMapDrag: false,
  },
  {
    name: 'maplibre_dom_canvas',
    query: 'maplibre=1&space=0&presentation=dom&globeOpacity=1&globeInteractive=1&composite=1',
    expectMapDrag: false,
  },
];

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

const result = {
  generatedAt: new Date().toISOString(),
  url: baseUrl,
  scenarios: [],
};

try {
  for (const scenario of SCENARIOS) {
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(180000);
    page.setDefaultTimeout(180000);
    await page.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1, isMobile: false });
    const logs = [];
    page.on('console', (m) => {
      const text = m.text();
      if (text.includes('[globe-timing]')) logs.push(text);
    });
    page.on('pageerror', (e) => logs.push(`[pageerror] ${e.message}`));
    const url = `${baseUrl}?${scenario.query}&frozen=1&lat=26&lon=74&dist=3.68&sun=34&sunLat=16&lighting=fusion&clouds=1&aurora=1&rings=1&bloom=1&time=0`;
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await page.waitForFunction(() => window.__maplibreReady === true, { timeout: 120000, polling: 500 });
    await sleep(2000);
    const before = await page.evaluate(() => {
      const c = window.__maplibreMap.getCenter();
      return { lng: c.lng, lat: c.lat };
    });
    await page.mouse.move(720, 450);
    await page.mouse.down();
    await page.mouse.move(900, 450, { steps: 10 });
    await page.mouse.up();
    await sleep(1000);
    const after = await page.evaluate(() => {
      const c = window.__maplibreMap.getCenter();
      return { lng: c.lng, lat: c.lat };
    });
    const deltaLng = Number((after.lng - before.lng).toFixed(3));
    const mapDragged = Math.abs(deltaLng) > 0.5;
    const globeGesture = logs.some((l) => l.includes('globe gesture'));
    const ready = logs.some((l) => l.includes('"ready":true'));
    const maplibreReady = logs.some((l) => l.includes('maplibre ready'));
    const canvas = await page.evaluate(() =>
      Array.from(document.querySelectorAll('canvas')).map((c) => ({ w: c.width, h: c.height })),
    );
    result.scenarios.push({
      name: scenario.name,
      url,
      ready,
      maplibreReady,
      canvas,
      mapCenterBefore: before,
      mapCenterAfter: after,
      deltaLng,
      mapDragged,
      globeGesture,
      expectMapDrag: scenario.expectMapDrag,
      pass: mapDragged === scenario.expectMapDrag && ready && maplibreReady,
    });
    console.log(JSON.stringify(result.scenarios[result.scenarios.length - 1]));
    await page.close();
  }
  fs.mkdirSync(path.dirname(outFile), { recursive: true });
  fs.writeFileSync(outFile, `${JSON.stringify(result, null, 2)}\n`);
  console.log(`wrote ${outFile}`);
} finally {
  await browser.close();
}
