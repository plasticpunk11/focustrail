#!/usr/bin/env node
/**
 * Flutter Web POC 同参对拍截图（A0 起支持 5 个状态）。
 *
 * 用法：
 *   node tools/capture-globe-compare.mjs \
 *     [--url http://127.0.0.1:8080/?globePoc=1&frozen=1] \
 *     [--out docs/globe-baseline/a0/cur] \
 *     [--states global,terminator,aurora,nightCities,ringHorizon]
 *
 * `--states` 会为每个状态拼接 POC 测试视角参数；未指定时只抓 global。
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

const baseUrl = getArg('url', 'http://127.0.0.1:8080/?globePoc=1&frozen=1');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/a0/cur'));
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
// 诊断覆盖：--extra "aurora=0,clouds=0"（状态参数之后写入，可关闭单层）
const extraParams = (getArg('extra', '') || '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const stateNames = getArg('states', 'global')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);

// 与参考项目 CAMERA_PRESETS / App.tsx 默认值保持一致（见 docs/explore-globe-route-a-fidelity-plan.md §4.1）
const STATES = {
  ...GLOBE_PRESETS,
  global: { lat: 26, lon: 74, dist: 3.68, sun: 34, sunLat: 16, lighting: 'fusion', clouds: 1, aurora: 1, rings: 1 },
  terminator: { lat: 22, lon: 108, dist: 3.05, sun: 32, sunLat: 16, lighting: 'fusion', clouds: 1, aurora: 1, rings: 1 },
  aurora: { lat: 68, lon: 18, dist: 2.38, sun: -135, sunLat: -14, lighting: 'fusion', clouds: 1, aurora: 1, rings: 1 },
  nightCities: { lat: 34, lon: 122, dist: 2.22, sun: 34, sunLat: 16, lighting: 'night', clouds: 1, aurora: 1, rings: 1 },
  ringHorizon: { lat: 14, lon: 58, dist: 4.35, sun: -32, sunLat: 12, lighting: 'fusion', clouds: 1, aurora: 1, rings: 1 },
};

for (const name of stateNames) {
  if (!STATES[name]) {
    console.error(`unknown state: ${name}. known: ${Object.keys(STATES).join(', ')}`);
    process.exit(2);
  }
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });

function buildUrl(stateName) {
  const u = new URL(baseUrl);
  u.searchParams.set('globePoc', '1');
  u.searchParams.set('frozen', '1');
  for (const [k, v] of Object.entries(STATES[stateName])) {
    if (k === 'label' || k === 'refKey' || k === 'refSun') continue;
    u.searchParams.set(k, String(v));
  }
  for (const pair of extraParams) {
    const [k, v] = pair.split('=').map((s) => s.trim());
    if (k) u.searchParams.set(k, v ?? '0');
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
    '--use-gl=angle',
    '--use-angle=swiftshader',
    '--enable-webgl',
    '--ignore-gpu-blocklist',
    '--no-proxy-server',
  ],
});

try {
  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(60000);
  page.on('console', (m) => {
    if (m.type() === 'error') console.error('[browser]', m.text());
  });
  page.on('pageerror', (e) => console.error('[pageerror]', e.message));

  for (const stateName of stateNames) {
    const url = buildUrl(stateName);
    for (const vp of [
      { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
      { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
    ]) {
      await page.setViewport({ width: vp.width, height: vp.height, deviceScaleFactor: 1, isMobile: vp.isMobile });
      await page.goto(url, { waitUntil: 'domcontentloaded' });
      await page.waitForFunction(
        () => {
          const names = performance.getEntriesByType('resource').map((e) => e.name);
          // A1 起桌面会加载 4K day/night，故用前缀同时覆盖 2K/4K 档。
          const needed = ['earth_day_', 'earth_night_', 'earth_normal_2k', 'earth_data_2k', 'earth_dark_2k', 'cloud_2k', 'noise_1k'];
          return needed.every((n) => names.some((u) => u.includes(n)));
        },
        { timeout: 90000, polling: 500 }
      );
      // 等待首帧渲染 + 纹理上传
      await new Promise((r) => setTimeout(r, 2500));
      const file = path.join(outDir, `${stateName}_${vp.tag}.png`);
      await page.screenshot({ path: file });
      const info = await page.evaluate(() => ({
        canvas: Array.from(document.querySelectorAll('canvas')).map((c) => ({ w: c.width, h: c.height })),
        globeAssets: performance.getEntriesByType('resource')
          .filter((e) => e.name.includes('assets/globe/') || e.name.includes('.frag'))
          .map((e) => e.name.split('/').slice(-2).join('/')),
      }));
      console.log(JSON.stringify({ frame: `${stateName}_${vp.tag}`, url, file, info }));
    }
  }
} finally {
  await browser.close();
}
