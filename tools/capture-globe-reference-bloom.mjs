#!/usr/bin/env node
/**
 * B4：参考项目 Bloom 开关 A/B 取帧（只用于诊断，不改参考磁盘源码）。
 *
 * 做法：用 puppeteer 拦截 Vite 返回的 `GlobeViewport.tsx` 模块，
 * 只在该请求的响应里注入 `window.__bloomPass` 与 `window.__bloomEnabled` 开关，
 * 然后在同一页面、同一相机/太阳/相位下分别截「Bloom 开 / 关」两帧，
 * 两帧之差即参考 UnrealBloomPass 的 bloom 溢出场。
 *
 * 相位冻结：参考的 tick 用 performance.now() 计算 delta（下限 0.001s），
 * 这里在 setup 完成后再把 performance.now 固定，使 A/B 之间只有约 1ms/帧 的漂移。
 *
 * 用法：
 *   node tools/capture-globe-reference-bloom.mjs \
 *     [--url http://127.0.0.1:3100/] \
 *     [--out docs/globe-baseline/b4/ref] \
 *     [--state default] [--viewport desktop_1440x900]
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

const url = getArg('url', 'http://127.0.0.1:3100/');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b4/ref'));
const state = getArg('state', 'default');
const viewportTag = getArg('viewport', 'desktop_1440x900');
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');

const preset = GLOBE_PRESETS[state];
if (!preset) {
  console.error(`unknown preset: ${state}`);
  process.exit(2);
}
const VIEWPORTS = {
  desktop_1440x900: { width: 1440, height: 900, isMobile: false },
  mobile_390x844: { width: 390, height: 844, isMobile: true },
};
const vp = VIEWPORTS[viewportTag];
if (!vp) {
  console.error(`unknown viewport: ${viewportTag}`);
  process.exit(2);
}

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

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
});

const meta = { generatedAt: new Date().toISOString(), url, state, preset, viewport: viewportTag, frames: [] };

try {
  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(180000);
  page.on('pageerror', (e) => console.error('[pageerror]', e.message));
  await page.setViewport({ ...vp, deviceScaleFactor: 1 });
  await page.evaluateOnNewDocument(() => {
    try { localStorage.clear(); } catch { /* ignore */ }
  });
  await page.setRequestInterception(true);
  page.on('request', async (req) => {
    const u = req.url();
    if (!u.includes('/src/components/GlobeViewport.tsx')) {
      await req.continue();
      return;
    }
    try {
      const res = await fetch(u);
      let body = await res.text();
      const before = body;
      body = body.replace('bloomPass.enabled = true;', 'bloomPass.enabled = true; window.__bloomPass = bloomPass;');
      body = body.replace(
        'bloomPass.enabled = bloomPass.strength > .005;',
        'bloomPass.enabled = window.__bloomEnabled !== false && bloomPass.strength > .005;',
      );
      if (body === before) {
        console.error('[inject] bloomPass 注入点未命中，参考源码可能已变化');
      }
      await req.respond({
        status: 200,
        contentType: 'application/javascript; charset=utf-8',
        body,
      });
    } catch (e) {
      console.error('[inject] failed', e.message);
      await req.continue();
    }
  });

  await page.goto(url, { waitUntil: 'domcontentloaded' });
  // 等纹理与瓦片就绪（与 B0 参考帧口径一致）
  await page.waitForFunction(
    () => {
      const es = performance.getEntriesByType('resource').map((e) => e.name);
      const nasa = ['earth-night.jpg', 'earth-topology.png', 'earth-dark.jpg', 'earth-water.png'];
      return (
        nasa.every((n) => es.some((u) => u.includes(n))) &&
        es.filter((u) => u.includes('naturalearthtiles')).length >= 8
      );
    },
    { timeout: 180000, polling: 500 },
  );
  await sleep(2500);

  const info = await page.evaluate(() => {
    const c = document.createElement('canvas');
    const gl = c.getContext('webgl2');
    const ext = gl && gl.getExtension('WEBGL_debug_renderer_info');
    return {
      renderer: ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : 'n/a',
      dpr: window.devicePixelRatio,
      hooked: typeof window.__bloomPass === 'object' && window.__bloomPass != null,
    };
  });
  meta.renderer = info.renderer;
  if (!info.hooked) throw new Error('bloom pass hook not installed');

  await page.keyboard.press(' '); // 关闭自动旋转
  await sleep(500);
  await page.keyboard.press(preset.refKey);
  await sleep(9000);
  const sliderOk = await page.evaluate((v) => {
    const el = document.querySelector('#sun-angle-slider');
    if (!el) return false;
    const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    setter.call(el, String(v));
    el.dispatchEvent(new Event('input', { bubbles: true }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
    return true;
  }, preset.refSun);
  await sleep(700);
  await page.keyboard.press('h'); // 隐藏 HUD
  await sleep(600);
  // B4：HUD/标签/Pin 是 DOM 覆盖层且带 CSS 动画，会淹没 bloom 差值；
  // 只保留 canvas 及其祖先链，其余覆盖层一律隐藏（只影响本次诊断会话）。
  const hiddenOverlays = await page.evaluate(() => {
    const canvas = document.querySelector('canvas');
    if (!canvas) return 0;
    const keep = new Set();
    for (let n = canvas; n; n = n.parentElement) keep.add(n);
    let hidden = 0;
    document.querySelectorAll('body *').forEach((el) => {
      if (keep.has(el) || el.contains(canvas)) return;
      if (el.style.visibility !== 'hidden') {
        el.style.visibility = 'hidden';
        hidden += 1;
      }
    });
    return hidden;
  });
  console.log(`[overlay] hidden ${hiddenOverlays} elements`);
  await sleep(600);

  // 冻结相位（tick 的 delta 下限 0.001s，这里把 now 固定后每帧只前进 1ms）
  await page.evaluate(() => {
    const frozen = performance.now();
    performance.now = () => frozen;
  });
  // 等瓦片流式加载收敛，否则相邻帧的地表细节变化会淹没 bloom 差值。
  await sleep(12000);

  async function shot(name) {
    const file = path.join(outDir, `${name}_${state}_${viewportTag}.png`);
    const buf = await page.screenshot({ type: 'png' });
    fs.writeFileSync(file, buf);
    meta.frames.push({ name, file: path.relative(REPO_ROOT, file).replaceAll('\\', '/'), bytes: buf.length });
    console.log(JSON.stringify({ frame: name, bytes: buf.length }));
    return buf;
  }

  // 快速 A/B/A/B：两对开/关用于区分 bloom 与瓦片/动画噪声。
  await shot('bloomOn');
  await page.evaluate(() => { window.__bloomEnabled = false; });
  await sleep(250);
  await shot('bloomOff');
  await page.evaluate(() => { window.__bloomEnabled = true; });
  await sleep(250);
  await shot('bloomOn2');
  await page.evaluate(() => { window.__bloomEnabled = false; });
  await sleep(250);
  await shot('bloomOff2');

  meta.sliderOk = sliderOk;
  meta.bloomState = await page.evaluate(() => {
    const b = window.__bloomPass;
    return b ? { enabled: b.enabled, strength: b.strength, threshold: b.threshold, radius: b.radius } : null;
  });
  fs.writeFileSync(path.join(outDir, `bloom-ab-${state}-${viewportTag}.json`), `${JSON.stringify(meta, null, 2)}\n`);
  console.log(`[done] ${outDir}`);
} finally {
  await browser.close();
}
