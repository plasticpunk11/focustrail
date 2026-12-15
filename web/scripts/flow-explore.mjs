import puppeteer from 'puppeteer-core';

const mobile = process.env.MOBILE === '1';
const width = mobile ? 430 : 1280;
const height = mobile ? 920 : 900;
const tag = mobile ? 'm' : 'd';
const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';

const browser = await puppeteer.launch({
  executablePath: exe,
  headless: false,
  args: [
    '--no-sandbox',
    '--disable-background-timer-throttling',
    '--disable-renderer-backgrounding',
    '--disable-backgrounding-occluded-windows',
    '--window-position=0,0',
    `--window-size=${width},${height + 120}`,
    ...(process.env.SHOT_PROXY ? [`--proxy-server=${process.env.SHOT_PROXY}`] : []),
  ],
  defaultViewport: {
    width,
    height,
    deviceScaleFactor: mobile ? 2 : 1,
    isMobile: mobile,
    hasTouch: mobile,
  },
});
const page = await browser.newPage();
await page.bringToFront();
const logs = [];
page.on('pageerror', (e) => logs.push(`pageerror:${e.message}`));
page.on('console', (m) => {
  if (m.type() === 'error') logs.push(`console:${m.text()}`);
});
page.on('response', (r) => {
  if (r.status() >= 400) logs.push(`HTTP ${r.status()} ${r.url()}`);
});

const wait = (ms) => new Promise((r) => setTimeout(r, ms));

await page.goto('http://localhost:4173/explore/', {
  waitUntil: 'networkidle2',
  timeout: 120000,
});
try {
  await page.waitForFunction(() => !document.querySelector('.map-state'), { timeout: 60000 });
} catch {
  logs.push('map not ready');
}
await wait(2500);
await page.screenshot({ path: `.shots/p1/explore-${tag}-idle.png` });

await page.click('.cap-main');
await page.waitForSelector('.search-panel', { timeout: 10000 });
await wait(500);
await page.screenshot({ path: `.shots/p1/explore-${tag}-search.png` });

await page.click('.result-row');
await wait(Number(process.env.SELECT_WAIT || 5000));
await page.screenshot({ path: `.shots/p1/explore-${tag}-selected.png` });

const mapInfo = await page.evaluate(() => {
  const m = window.__ftmap;
  if (!m) return null;
  return {
    zoom: m.getZoom(),
    center: m.getCenter(),
    style: m.isStyleLoaded(),
    loaded: m.loaded(),
    selected: m.queryRenderedFeatures({ layers: ['routes-selected'] }).length,
  };
});
const bubbleText = await page.evaluate(
  () => document.querySelector('.bubble')?.textContent || '',
);

const bubble = await page.$('.bubble');
if (bubble) {
  await Promise.all([
    page.waitForNavigation({ waitUntil: 'networkidle2', timeout: 60000 }).catch(() => null),
    page.click('.bubble'),
  ]);
}
await wait(3000);
const detailUrl = page.url();
await page.screenshot({ path: `.shots/p1/detail-${tag}.png`, fullPage: true });

console.log(JSON.stringify({ mapInfo, bubbleText, detailUrl, logs: logs.slice(0, 20) }, null, 1));
await browser.close();