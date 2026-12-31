#!/usr/bin/env node
/**
 * B3 起路线 C 单会话批处理截图：一次 Chrome 启动 + 一次页面加载，
 * 通过 dev-only `window.__globePoc.apply({...})` 切换预设/图层/时间，不 reload。
 *
 * 用法：
 *   node tools/capture-globe-batch.mjs \
 *     [--url http://127.0.0.1:8765/] \
 *     [--out docs/globe-baseline/b3/cur] \
 *     [--states default,sunrise,sunset,noon,polarNight,auroraCloseup] \
 *     [--viewports desktop_1440x900,mobile_390x844] \
 *     [--diag-state auroraCloseup] [--diag-layers borders,stars,meteors,rings,dust] \
 *     [--meteor-time 10] [--tag-suffix _x] \
 *     [--profile D:/Temp/globe-chrome-profile] [--no-warmup] \
 *     [--timings-out docs/globe-baseline/b3/timings.json]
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
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b3/cur'));
const tagSuffix = getArg('tag-suffix', '');
const stateNames = getArg('states', 'default,auroraCloseup')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const viewportNames = getArg('viewports', 'desktop_1440x900,mobile_390x844')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const diagStates = getArg('diag-state', '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const diagLayers = getArg('diag-layers', 'borders,stars,meteors,rings,dust')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const meteorTime = Number(getArg('meteor-time', '10'));
const profileDir = getArg('profile', '');
const timingsOut = getArg('timings-out', '');
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const settleTimeoutMs = Number(getArg('settle-timeout', '8000'));

for (const n of stateNames) {
  if (!GLOBE_PRESETS[n]) {
    console.error(`unknown preset: ${n}`);
    process.exit(2);
  }
}

const VIEWPORTS = {
  desktop_1440x900: { width: 1440, height: 900, isMobile: false },
  mobile_390x844: { width: 390, height: 844, isMobile: true },
};
for (const n of viewportNames) {
  if (!VIEWPORTS[n]) {
    console.error(`unknown viewport: ${n}`);
    process.exit(2);
  }
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function presetParams(stateName, overrides = {}) {
  const preset = GLOBE_PRESETS[stateName];
  const params = {};
  for (const [k, v] of Object.entries(preset)) {
    if (k === 'label' || k === 'refKey' || k === 'refSun') continue;
    params[k] = v;
  }
  return {
    stars: 1,
    meteors: 1,
    borders: 1,
    dust: 1,
    space: 1,
    frozen: 1,
    time: preset.time ?? 0,
    ...params,
    ...overrides,
  };
}

function urlWithQuery(params) {
  const u = new URL(baseUrl);
  for (const [k, v] of Object.entries(params)) u.searchParams.set(k, String(v));
  return u.toString();
}

const launchArgs = [
  '--no-sandbox',
  '--disable-setuid-sandbox',
  '--disable-dev-shm-usage',
  '--enable-gpu',
  '--ignore-gpu-blocklist',
  '--use-angle=d3d11',
  '--enable-webgl',
  '--no-proxy-server',
  '--window-size=1440,900',
];
const browser = await puppeteer.launch({
  executablePath: chromePath,
  headless: true,
  args: launchArgs,
  ...(profileDir ? { userDataDir: profileDir } : {}),
});

const timings = {
  generatedAt: new Date().toISOString(),
  url: baseUrl,
  warmup: !hasFlag('no-warmup'),
  profile: profileDir || null,
  viewportReloads: 0,
  loadMs: null,
  captureMs: 0,
  frames: [],
};

let currentViewport = null;

async function openGlobePage(url) {
  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(180000);
  if (currentViewport != null) await page.setViewport(currentViewport);
  let ready = false;
  let firstFrame = false;
  let setupError = null;
  page.on('console', (m) => {
    const text = m.text();
    if (text.includes('[globe-timing]')) {
      console.log('[console]', text);
      if (text.includes('"ready":true')) ready = true;
      if (text.includes('"event":"first-frame"')) firstFrame = true;
      if (text.includes('setup error')) setupError = text;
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
  if (!ready) throw new Error('SceneView did not become ready in 180s');
  if (!firstFrame) throw new Error('first-frame signal not received in 180s');
  return { page, loadMs: Date.now() - startedAt };
}

/// 移动视口仿真会触发 Chrome 重载页面（`isMobile`/`hasTouch` 变更），
/// 重载后 `window.__globePoc` 会重建；这里等它重新就绪并产生帧。
async function waitForPoc(page) {
  const deadline = Date.now() + 180000;
  while (Date.now() < deadline) {
    const state = await page
      .evaluate(() => {
        const api = window.__globePoc;
        if (!api) return { present: false, ready: false, frames: 0 };
        return {
          present: true,
          ready: api.ready === true,
          frames: api.frames || 0,
        };
      })
      .catch(() => ({ present: false, ready: false, frames: 0 }));
    if (state.present && state.ready && state.frames > 0) return true;
    await sleep(250);
  }
  return false;
}

try {
  if (timings.warmup) {
    const { page: warmPage, loadMs } = await openGlobePage(
      urlWithQuery(presetParams('default')),
    );
    console.log(`[warmup] ${loadMs} ms`);
    await sleep(1500);
    await warmPage.close();
  }

  const initialUrl = urlWithQuery(presetParams(stateNames[0]));
  let { page, loadMs } = await openGlobePage(initialUrl);
  timings.loadMs = loadMs;
  console.log(`[load] ${loadMs} ms`);

  async function applyState(params) {
    const before = await page.evaluate(() => window.__globePoc?.frames ?? 0);
    await page.evaluate((p) => window.__globePoc.apply(p), params);
    const deadline = Date.now() + settleTimeoutMs;
    while (Date.now() < deadline) {
      const frames = await page.evaluate(() => window.__globePoc?.frames ?? 0);
      if (frames >= before + 2) return frames;
      await sleep(100);
    }
    return null;
  }

  async function applyViewport(targetPage, vpName) {
    const vp = { ...VIEWPORTS[vpName], deviceScaleFactor: 1 };
    const reloads =
      currentViewport != null &&
      (currentViewport.isMobile !== vp.isMobile ||
        currentViewport.hasTouch !== vp.hasTouch);
    currentViewport = vp;
    await targetPage.setViewport(vp);
    if (!reloads) return;
    timings.viewportReloads += 1;
    const ok = await waitForPoc(targetPage);
    if (!ok) {
      throw new Error(`POC not ready after viewport reload (${vpName})`);
    }
  }

  async function captureStable(file, params) {
    const t0 = Date.now();
    for (let attempt = 0; attempt < 3; attempt++) {
      await applyState(params);
      let last = null;
      for (let i = 0; i < 8; i++) {
        const buf = await page.screenshot({ type: 'png' });
        if (buf.length < 20000) {
          last = null;
          break;
        }
        if (last && last.equals(buf)) {
          fs.writeFileSync(file, buf);
          const ms = Date.now() - t0;
          timings.captureMs += ms;
          return { ms, bytes: buf.length };
        }
        last = buf;
        await sleep(150);
      }
      if (last) {
        fs.writeFileSync(file, last);
        const ms = Date.now() - t0;
        timings.captureMs += ms;
        return { ms, bytes: last.length, stable: false };
      }
      // 空白帧：重载兜底（正常流程不会走到）。
      console.warn(`[blank] reload retry for ${path.basename(file)}`);
      await page.close();
      const reopened = await openGlobePage(initialUrl);
      page = reopened.page;
    }
    throw new Error(`blank frame after retries: ${file}`);
  }

  // 视口循环放外层：移动视口仿真会重载页面，状态循环在内层才能复用同一次加载。
  for (const vpName of viewportNames) {
    await applyViewport(page, vpName);
    for (const stateName of stateNames) {
      const params = presetParams(stateName);
      const file = path.join(
        outDir,
        `${stateName}_${vpName}${tagSuffix ? `_${tagSuffix}` : ''}.png`,
      );
      const res = await captureStable(file, params);
      const frame = {
        frame: path.basename(file),
        kind: 'preset',
        state: stateName,
        viewport: vpName,
        ms: res.ms,
        bytes: res.bytes,
      };
      timings.frames.push(frame);
      console.log(JSON.stringify(frame));
    }
  }

  for (const diagState of diagStates) {
    if (!GLOBE_PRESETS[diagState]) {
      throw new Error(`unknown diag state: ${diagState}`);
    }
    for (const vpName of viewportNames) {
      await applyViewport(page, vpName);
      for (const layer of diagLayers) {
        const params = presetParams(diagState, { [layer]: 0 });
        if (layer === 'meteors') params.time = meteorTime;
        const file = path.join(
          outDir,
          `${diagState}_${vpName}_no${layer}${tagSuffix ? `_${tagSuffix}` : ''}.png`,
        );
        const res = await captureStable(file, params);
        const frame = {
          frame: path.basename(file),
          kind: 'diag',
          state: diagState,
          viewport: vpName,
          layerOff: layer,
          ms: res.ms,
          bytes: res.bytes,
        };
        timings.frames.push(frame);
        console.log(JSON.stringify(frame));
      }
      // 流星激活帧（time=meteorTime 命中第一条流星窗口），用于验证流星形态。
      const meteorParams = presetParams(diagState, { time: meteorTime });
      const meteorFile = path.join(
        outDir,
        `${diagState}_${vpName}_meteor-on${tagSuffix ? `_${tagSuffix}` : ''}.png`,
      );
      const meteorRes = await captureStable(meteorFile, meteorParams);
      const frame = {
        frame: path.basename(meteorFile),
        kind: 'diag',
        state: diagState,
        viewport: vpName,
        meteorTime,
        ms: meteorRes.ms,
        bytes: meteorRes.bytes,
      };
      timings.frames.push(frame);
      console.log(JSON.stringify(frame));
    }
  }

  if (timingsOut) {
    const p = path.resolve(REPO_ROOT, timingsOut);
    fs.mkdirSync(path.dirname(p), { recursive: true });
    fs.writeFileSync(p, JSON.stringify(timings, null, 2));
  }
  console.log(
    `[done] load=${timings.loadMs}ms capture=${timings.captureMs}ms frames=${timings.frames.length}`,
  );
} finally {
  await browser.close();
}
