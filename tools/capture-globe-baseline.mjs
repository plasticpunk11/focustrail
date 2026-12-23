#!/usr/bin/env node
/**
 * B0 基准帧抓取（参考项目 cinematic + fusion 加载完成态）
 *
 * 用法：
 *   node tools/capture-globe-baseline.mjs [--url http://127.0.0.1:3000/] [--out docs/globe-baseline]
 *
 * 前提：
 *   1. 参考项目 Vite dev server 已启动（src/App.tsx 默认 cinematic + fusion）
 *   2. puppeteer-core 已装在 .temp/ego-b0
 *   3. 可达 jsdelivr / klokantech.github.io（默认经 127.0.0.1:7897 代理）
 *
 * 说明：每次导航前清空 localStorage，保证回到 DEFAULT_PREFS；按 H 隐藏 HUD、Space 关自动旋转。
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
const url = getArg('url', 'http://127.0.0.1:3000/');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline'));
const proxy = getArg('proxy', 'http://127.0.0.1:7897');
const chromePath = 'C:/Program Files/Google/Chrome/Application/chrome.exe';

const tmpRequire = createRequire(path.join(REPO_ROOT, '.temp/ego-b0/package.json'));
const puppeteer = tmpRequire('puppeteer-core');
fs.mkdirSync(outDir, { recursive: true });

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
    `--proxy-server=${proxy}`,
    '--proxy-bypass-list=<-loopback>',
    '--window-size=1440,900',
  ],
});

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function resourceStats(page) {
  return page.evaluate(() => {
    const es = performance.getEntriesByType('resource');
    const pick = (k) => es.filter((e) => e.name.includes(k));
    return {
      total: es.length,
      nasa: pick('three-globe/example/img').map((e) => e.name.split('/').pop()),
      ne2Tiles: pick('naturalearthtiles').length,
      esriTiles: pick('arcgisonline').length,
      canvas: Array.from(document.querySelectorAll('canvas')).map((c) => ({
        w: c.width, h: c.height, cw: c.clientWidth, ch: c.clientHeight,
      })),
    };
  });
}

async function waitForLoaded(page) {
  await page.waitForFunction(
    () => {
      const es = performance.getEntriesByType('resource').map((e) => e.name);
      const nasa = ['earth-night.jpg', 'earth-topology.png', 'earth-dark.jpg', 'earth-water.png'];
      return nasa.every((n) => es.some((u) => u.includes(n))) &&
        es.filter((u) => u.includes('naturalearthtiles')).length >= 8;
    },
    { timeout: 120000, polling: 500 }
  );
  await sleep(3000);
}

async function capture(page, name, preset) {
  const file = path.join(outDir, `${name}.png`);
  await page.screenshot({ path: file });
  const stats = await resourceStats(page);
  console.log(JSON.stringify({ frame: name, preset, file, stats }));
}

try {
  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(60000);
  await page.evaluateOnNewDocument(() => {
    try { localStorage.clear(); } catch { /* ignore */ }
  });

  for (const vp of [
    { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
    { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
  ]) {
    await page.setViewport({ width: vp.width, height: vp.height, deviceScaleFactor: 1, isMobile: vp.isMobile });
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await waitForLoaded(page);
    await page.keyboard.press('h'); // zen HUD
    await page.keyboard.press('Space'); // 关闭自动旋转
    await sleep(600);
    await capture(page, `global_${vp.tag}`, 'global (lat26 lon74 dist3.68 sun34/16)');

    await page.keyboard.press('3'); // aurora 预设
    await sleep(3400);
    await capture(page, `aurora_${vp.tag}`, 'aurora (lat68 lon18 dist2.38 sun-135/-14)');

    await page.keyboard.press('5'); // ringHorizon 预设
    await sleep(3500);
    await capture(page, `ringHorizon_${vp.tag}`, 'ringHorizon (lat14 lon58 dist4.35 sun-32/12)');
  }
} finally {
  await browser.close();
}
