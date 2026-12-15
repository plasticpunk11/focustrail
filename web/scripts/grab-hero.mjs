import puppeteer from 'puppeteer-core';

const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const url = process.argv[2] || 'http://localhost:4173/experience/';
const out = process.argv[3] || '.shots/p1/hero-map.png';

const browser = await puppeteer.launch({
  executablePath: exe,
  headless: false,
  args: ['--no-sandbox',
  '--disable-background-timer-throttling',
  '--disable-renderer-backgrounding',
  '--disable-backgrounding-occluded-windows',
  '--window-position=0,0', '--window-size=1440,980'],
  defaultViewport: { width: 1440, height: 900, deviceScaleFactor: 1 },
});
const page = await browser.newPage();
await page.bringToFront();
const logs = [];
page.on('pageerror', (e) => logs.push(`pageerror:${e.message}`));
page.on('response', (r) => {
  if (r.status() >= 400) logs.push(`HTTP ${r.status()} ${r.url()}`);
});

await page.goto(url, { waitUntil: 'networkidle2', timeout: 120000 });
try {
  await page.waitForFunction(() => !document.querySelector('.ft-state'), { timeout: 90000 });
} catch {
  logs.push('wait-ready timeout');
}
await new Promise((r) => setTimeout(r, 25000));
await page.evaluate(() => {
  for (const sel of [
    '.ft-top',
    '.ft-card',
    '.maplibregl-ctrl-bottom-left',
    '.maplibregl-ctrl-bottom-right',
  ]) {
    document.querySelectorAll(sel).forEach((el) => {
      el.style.display = 'none';
    });
  }
});
await new Promise((r) => setTimeout(r, 500));
await page.screenshot({ path: out });
const info = await page.evaluate(() => { const c=document.querySelector(".ft-map canvas"); return {canvas: c?[c.width,c.height]:null, bg: getComputedStyle(document.querySelector(".ft-map")||document.body).backgroundColor, state: document.querySelector(".ft-state")?.textContent||""}; });
console.log(JSON.stringify({ out, info, logs }, null, 1));
await browser.close();