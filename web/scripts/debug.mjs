import puppeteer from 'puppeteer-core';

const url = process.argv[2] || 'http://localhost:4173/experience/';
const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const browser = await puppeteer.launch({
  executablePath: exe,
  headless: false,
  args: ['--no-sandbox', '--window-size=1280,900'],
  defaultViewport: { width: 1280, height: 900, deviceScaleFactor: 1 },
});
const page = await browser.newPage();
const logs = [];
page.on('pageerror', (e) => logs.push('pageerror:' + e.message));
await page.goto(url, { waitUntil: 'networkidle2', timeout: 90000 });
try {
  await page.waitForFunction(() => !document.querySelector('.ft-state'), { timeout: 60000 });
} catch { logs.push('not-ready'); }
await new Promise((r) => setTimeout(r, 9000));

const info = await page.evaluate(() => {
  const rect = (el) => { if (!el) return null; const r = el.getBoundingClientRect(); return { w: Math.round(r.width), h: Math.round(r.height) }; };
  const map = window.__ftmap;
  const canvas = document.querySelector('.ft-map canvas');
  let styleLoaded = null, terrain = null, zoom = null, pitch = null, center = null, tilesLoaded = null;
  if (map) {
    try { styleLoaded = map.isStyleLoaded(); } catch {}
    try { terrain = !!map.getTerrain(); } catch {}
    try { zoom = map.getZoom(); pitch = map.getPitch(); center = map.getCenter(); } catch {}
  }
  return {
    inner: { w: window.innerWidth, h: window.innerHeight },
    shell: rect(document.querySelector('.ft-shell')),
    mapDiv: rect(document.querySelector('.ft-map')),
    canvasCss: rect(canvas),
    canvasAttr: canvas ? { w: canvas.width, h: canvas.height } : null,
    styleLoaded, terrain, zoom, pitch, center,
    hasMap: !!map,
  };
});
await page.screenshot({ path: '.shots/exp-debug.png' });
console.log(JSON.stringify({ info, logs }, null, 1));
await browser.close();