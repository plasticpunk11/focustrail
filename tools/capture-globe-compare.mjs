#!/usr/bin/env node
/**
 * B1a 起：Flutter Web 球体 POC 同参对拍截图。
 *
 * 用法：
 *   node tools/capture-globe-compare.mjs [--url http://127.0.0.1:8080/?globePoc=1&frozen=1] [--out docs/globe-baseline/b1a]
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
const url = getArg('url', 'http://127.0.0.1:8080/?globePoc=1&frozen=1');
const outDir = path.resolve(REPO_ROOT, getArg('out', 'docs/globe-baseline/b1a'));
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
  for (const vp of [
    { tag: 'mobile_390x844', width: 390, height: 844, isMobile: true },
    { tag: 'desktop_1440x900', width: 1440, height: 900, isMobile: false },
  ]) {
    await page.setViewport({ width: vp.width, height: vp.height, deviceScaleFactor: 1, isMobile: vp.isMobile });
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await page.waitForFunction(
      () => {
        const names = performance.getEntriesByType('resource').map((e) => e.name);
        const needed = ['earth_day_2k', 'earth_night_2k', 'earth_normal_2k', 'earth_data_2k', 'earth_dark_2k', 'cloud_2k', 'noise_1k'];
        return needed.every((n) => names.some((u) => u.includes(n)));
      },
      { timeout: 90000, polling: 500 }
    );
    // 等待首帧渲染 + 纹理上传
    await new Promise((r) => setTimeout(r, 2500));
    const file = path.join(outDir, `global_${vp.tag}.png`);
    await page.screenshot({ path: file });
    const info = await page.evaluate(() => ({
      canvas: Array.from(document.querySelectorAll('canvas')).map((c) => ({ w: c.width, h: c.height })),
      globeAssets: performance.getEntriesByType('resource')
        .filter((e) => e.name.includes('assets/globe/') || e.name.includes('.frag'))
        .map((e) => e.name.split('/').slice(-2).join('/')),
    }));
    console.log(JSON.stringify({ frame: `global_${vp.tag}`, file, info }));
  }
} finally {
  await browser.close();
}
