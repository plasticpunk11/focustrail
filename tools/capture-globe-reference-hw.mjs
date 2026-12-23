#!/usr/bin/env node
/**
 * A0：在硬件 GPU 上抓取参考项目的 5 个状态基准帧（手机 + 桌面共 10 张）。
 *
 * 用法：
 *   node tools/capture-globe-reference-hw.mjs \
 *     [--url http://127.0.0.1:3100/] \
 *     [--out docs/globe-baseline/hw-v2] \
 *     [--states global,terminator,aurora,nightCities,ringHorizon]
 *
 * 前提：
 *   1. 参考项目 Vite dev server 已启动（默认 cinematic + fusion，默认镜头 lat26/lon74/dist3.68）
 *   2. 本机有 Chrome；root `puppeteer-core` 已安装
 *   3. 可访问 jsdelivr / klokantech（NASA 4 张 + NE2 瓦片）
 *
 * 与 B0（SwiftShader）不同：本脚本使用 `--enable-gpu --use-angle=d3d11`，
 * 走参考项目的硬件后处理路径（UnrealBloom + Vignette + OutputPass ACES，曝光 1.06）。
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

const url = getArg('url', 'http://127.0.0.1:3100/');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/hw-v2'));
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const proxy = getArg('proxy', '');
const onlyStates = getArg('states', '')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);

const PRESETS = [
  { key: '1', name: 'global' },
  { key: '2', name: 'terminator' },
  { key: '3', name: 'aurora' },
  { key: '4', name: 'nightCities' },
  { key: '5', name: 'ringHorizon' },
].filter((p) => onlyStates.length === 0 || onlyStates.includes(p.name));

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
  launchArgs.push(`--proxy-server=${proxy}`, '--proxy-bypass-list=<-loopback>');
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
    };
  });
}

const meta = {
  generatedAt: new Date().toISOString(),
  url,
  outDir: path.relative(REPO_ROOT, outDir).replaceAll('\\', '/'),
  launchArgs,
  presets: PRESETS,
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
      try {
        localStorage.clear();
      } catch {
        /* ignore */
      }
    });
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await waitForLoaded(page);

    const info = await rendererInfo(page);
    if (!info.webgl2 || /swiftshader|llvmpipe|software/i.test(String(info.renderer))) {
      throw new Error(`hardware GPU required, got: ${JSON.stringify(info)}`);
    }

    await page.keyboard.press('h'); // 隐藏 HUD
    await page.keyboard.press(' '); // 关闭自动旋转
    await sleep(600);

    for (const preset of PRESETS) {
      await page.keyboard.press(preset.key);
      await sleep(5000); // 等 fly-to + 瓦片/图层稳定
      const file = path.join(outDir, `${preset.name}_${vp.tag}.png`);
      await page.screenshot({ path: file });
      const stats = await resourceStats(page);
      meta.frames.push({
        state: preset.name,
        viewport: vp.tag,
        file: path.relative(REPO_ROOT, file).replaceAll('\\', '/'),
        renderer: info.renderer,
        stats,
      });
      console.log(JSON.stringify({ frame: `${preset.name}_${vp.tag}`, file, renderer: info.renderer, stats }));
    }
    await page.close();
  }
  fs.writeFileSync(path.join(outDir, 'capture-meta.json'), `${JSON.stringify(meta, null, 2)}\n`);
  console.log(`wrote ${path.join(outDir, 'capture-meta.json')}`);
} finally {
  await browser.close();
}
