#!/usr/bin/env node
/**
 * B0：参考项目 6 组同参对拍帧（默认/朝阳/日落/正午/极夜/极光特写）。
 *
 * 用法：
 *   node tools/capture-globe-reference-b0.mjs \
 *     [--url http://127.0.0.1:3100/] \
 *     [--out docs/globe-baseline/b0/ref] \
 *     [--states default,sunrise,sunset,noon,polarNight,auroraCloseup]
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

const url = getArg('url', 'http://127.0.0.1:3100/');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b0/ref'));
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const proxy = getArg('proxy', '');
const onlyStates = getArg('states', '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const names = (onlyStates.length ? onlyStates : GLOBE_PRESET_NAMES);
for (const n of names) {
  if (!GLOBE_PRESETS[n]) {
    console.error(`unknown preset: ${n}. known: ${GLOBE_PRESET_NAMES.join(', ')}`);
    process.exit(2);
  }
}

const VIEWPORTS = [
  { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
  { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
];

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });

const launchArgs = [
  '--no-sandbox',
  '--disable-setuid-sandbox',
  '--disable-dev-shm-usage',
  '--enable-gpu',
  '--ignore-gpu-blocklist',
  '--use-angle=d3d11',
  '--enable-webgl',
  '--window-size=1440,900',
];
if (proxy) {
  launchArgs.push(`--proxy-server=${proxy}`, `--proxy-bypass-list=<-loopback>`);
} else {
  launchArgs.push('--no-proxy-server');
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const browser = await puppeteer.launch({
  executablePath: chromePath,
  headless: true,
  args: launchArgs,
});

async function waitForLoaded(page) {
  await page.waitForFunction(
    () => {
      const es = performance.getEntriesByType('resource').map((e) => e.name);
      const nasa = ['earth-night.jpg', 'earth-topology.png', 'earth-dark.jpg', 'earth-water.png'];
      return (
        nasa.every((n) => es.some((u) => u.includes(n))) &&
        es.filter((u) => u.includes('naturalearthtiles')).length >= 8
      );
    },
    { timeout: 120000, polling: 500 }
  );
  await sleep(2500);
}

async function resourceStats(page) {
  return page.evaluate(() => {
    const es = performance.getEntriesByType('resource');
    const pick = (k) => es.filter((e) => e.name.includes(k));
    return {
      nasa: pick('three-globe/example/img').map((e) => e.name.split('/').pop()),
      ne2Tiles: pick('naturalearthtiles').length,
      esriTiles: pick('arcgisonline').length,
      canvas: Array.from(document.querySelectorAll('canvas')).map((c) => ({
        w: c.width, h: c.height, cw: c.clientWidth, ch: c.clientHeight,
      })),
    };
  });
}

async function rendererInfo(page) {
  return page.evaluate(() => {
    const c = document.createElement('canvas');
    const gl = c.getContext('webgl2');
    if (!gl) return { webgl2: false, renderer: 'n/a' };
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    return {
      webgl2: true,
      renderer: ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER),
      vendor: ext ? gl.getParameter(ext.UNMASKED_VENDOR_WEBGL) : gl.getParameter(gl.VENDOR),
      devicePixelRatio: window.devicePixelRatio,
      userAgent: navigator.userAgent,
    };
  });
}

async function setSunAngle(page, value) {
  return page.evaluate((v) => {
    const el = document.querySelector('#sun-angle-slider');
    if (!el) return false;
    const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    setter.call(el, String(v));
    el.dispatchEvent(new Event('input', { bubbles: true }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
    return true;
  }, value);
}

const meta = {
  generatedAt: new Date().toISOString(),
  url,
  outDir: path.relative(REPO_ROOT, outDir).replaceAll('\\', '/'),
  launchArgs,
  presets: names.map((n) => ({ name: n, ...GLOBE_PRESETS[n] })),
  frames: [],
};

try {
  for (const vp of VIEWPORTS) {
    const page = await browser.newPage();
    page.setDefaultNavigationTimeout(60000);
    page.on('pageerror', (e) => console.error('[pageerror]', e.message));
    await page.setViewport({
      width: vp.width,
      height: vp.height,
      deviceScaleFactor: 1,
      isMobile: vp.isMobile,
    });
    await page.evaluateOnNewDocument(() => {
      try { localStorage.clear(); } catch { /* ignore */ }
    });
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await waitForLoaded(page);
    const info = await rendererInfo(page);
    if (!info.webgl2 || /swiftshader|llvmpipe|software/i.test(String(info.renderer))) {
      throw new Error(`hardware GPU required, got: ${JSON.stringify(info)}`);
    }
    await page.keyboard.press(' '); // 关闭自动旋转
    await sleep(600);
    for (const name of names) {
      const preset = GLOBE_PRESETS[name];
      await page.keyboard.press(preset.refKey); // 切到参考相机预设
      await sleep(4200);
      const sliderOk = await setSunAngle(page, preset.refSun);
      await sleep(700);
      await page.keyboard.press('h'); // 隐藏 HUD
      await sleep(900);
      const file = path.join(outDir, `${name}_${vp.tag}.png`);
      await page.screenshot({ path: file });
      const stats = await resourceStats(page);
      meta.frames.push({
        state: name,
        viewport: vp.tag,
        file: path.relative(REPO_ROOT, file).replaceAll('\\', '/'),
        renderer: info.renderer,
        vendor: info.vendor,
        devicePixelRatio: info.devicePixelRatio,
        sliderOk,
        stats,
      });
      console.log(JSON.stringify({ frame: `${name}_${vp.tag}`, file, renderer: info.renderer, sliderOk, stats }));
    }
    await page.close();
  }
  fs.writeFileSync(path.join(outDir, 'capture-meta.json'), `${JSON.stringify(meta, null, 2)}\n`);
  console.log(`wrote ${path.join(outDir, 'capture-meta.json')}`);
} finally {
  await browser.close();
}
