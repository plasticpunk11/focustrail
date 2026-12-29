#!/usr/bin/env node
/**
 * B0.5 flutter_scene spike 同参截图（硬件 GPU，等待 SceneView ready）。
 *
 * 用法：
 *   node tools/capture-globe-spike.mjs \
 *     [--url http://127.0.0.1:8766/] \
 *     [--out docs/globe-baseline/b0.5/cur] \
 *     [--states default,sunrise,sunset,noon,polarNight,auroraCloseup] \
 *     [--extra "composite=1"] \
 *     [--tag-suffix composite]
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { GLOBE_PRESETS, GLOBE_PRESET_NAMES } from './globe-presets.mjs';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const baseUrl = getArg('url', 'http://127.0.0.1:8766/');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b0.5/cur'));
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const tagSuffix = getArg('tag-suffix', '');
const waitMs = Number(getArg('wait', '12000'));
const extraParams = (getArg('extra', '') || '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const stateNames = getArg('states', 'default')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
for (const n of stateNames) {
  if (!GLOBE_PRESETS[n]) {
    console.error(`unknown preset: ${n}. known: ${GLOBE_PRESET_NAMES.join(', ')}`);
    process.exit(2);
  }
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function buildUrl(stateName) {
  const u = new URL(baseUrl);
  u.searchParams.set('frozen', '1');
  for (const [k, v] of Object.entries(GLOBE_PRESETS[stateName])) {
    if (k === 'label' || k === 'refKey' || k === 'refSun') continue;
    u.searchParams.set(k, String(v));
  }
  for (const pair of extraParams) {
    const [k, v] = pair.split('=').map((s) => s.trim());
    if (k) u.searchParams.set(k, v ?? '1');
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
  // 新 Chrome 配置下首个页面可能长时间停留在黑屏（B0.5/B1 已记录），
  // 先用一个预热页把 GPU/着色器缓存热起来，避免首帧交付黑图。
  {
    const warmPage = await browser.newPage();
    warmPage.setDefaultNavigationTimeout(180000);
    let warmReady = false;
    warmPage.on('console', (m) => {
      if (m.text().includes('"ready":true')) warmReady = true;
    });
    await warmPage.setViewport({ width: 1440, height: 900, deviceScaleFactor: 1 });
    await warmPage.goto(buildUrl(stateNames[0]), { waitUntil: 'domcontentloaded' });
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
      console.log('[console]', text);
      if (text.includes('"ready":true')) ready = true;
      if (text.includes('setup error')) setupError = text;
    }
    if (m.type() === 'error') console.error('[browser]', text);
  });
  page.on('pageerror', (e) => console.error('[pageerror]', e.message));

  for (const stateName of stateNames) {
    const url = buildUrl(stateName);
    for (const vp of [
      { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
      { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
    ]) {
      ready = false;
      setupError = null;
      await page.setViewport({ width: vp.width, height: vp.height, deviceScaleFactor: 1, isMobile: vp.isMobile });
      await page.goto(url, { waitUntil: 'domcontentloaded' });
      const deadline = Date.now() + 180000;
      while (!ready && !setupError && Date.now() < deadline) {
        await sleep(500);
      }
      if (setupError) throw new Error(setupError);
      if (!ready) throw new Error('SceneView did not become ready in 180s');
      await sleep(waitMs);
      const file = path.join(outDir, `${stateName}_${vp.tag}${tagSuffix ? `_${tagSuffix}` : ''}.png`);
      let captured = false;
      for (let attempt = 0; attempt < 3; attempt++) {
        await page.screenshot({ path: file });
        if (fs.statSync(file).size >= 20000) {
          captured = true;
          break;
        }
        ready = false;
        setupError = null;
        await page.reload({ waitUntil: 'domcontentloaded' });
        const retryDeadline = Date.now() + 180000;
        while (!ready && !setupError && Date.now() < retryDeadline) await sleep(500);
        if (setupError) throw new Error(setupError);
        await sleep(waitMs);
      }
      if (!captured) throw new Error(`blank frame after retries: ${stateName}_${vp.tag}`);
      const info = await page.evaluate(() => ({
        canvas: Array.from(document.querySelectorAll('canvas')).map((c) => ({ w: c.width, h: c.height })),
        resources: performance.getEntriesByType('resource')
          .filter((e) => e.name.includes('assets/') || e.name.includes('shaderbundle') || e.name.includes('fmat'))
          .map((e) => e.name.split('/').slice(-2).join('/')),
      }));
      console.log(JSON.stringify({ frame: `${stateName}_${vp.tag}${tagSuffix ? `_${tagSuffix}` : ''}`, url, file, info }));
    }
  }
} finally {
  await browser.close();
}
