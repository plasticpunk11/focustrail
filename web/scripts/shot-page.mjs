import puppeteer from 'puppeteer-core';

const url = process.argv[2];
const out = process.argv[3] || '.shots/page.png';
const width = Number(process.argv[4] || 1280);
const height = Number(process.argv[5] || 900);
const mobile = process.env.MOBILE === '1';
const waitSelector = process.env.WAIT_SELECTOR || '';
const waitGone = process.env.WAIT_GONE || '';
const settleMs = Number(process.env.SETTLE_MS || 3500);

if (!url) {
  console.error('usage: node scripts/shot-page.mjs <url> <out> [width] [height]');
  process.exit(1);
}

const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const args = ['--no-sandbox',
  '--disable-background-timer-throttling',
  '--disable-renderer-backgrounding',
  '--disable-backgrounding-occluded-windows',
  '--window-position=0,0', `--window-size=${width},${height + 120}`];

const browser = await puppeteer.launch({
  executablePath: exe,
  headless: false,
  args,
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
page.on('console', (m) => {
  if (m.type() === 'error' || m.type() === 'warning') {
    logs.push(`console:${m.type()}:${m.text()}`);
  }
});
page.on('pageerror', (e) => logs.push(`pageerror:${e.message}`));
page.on('response', (r) => {
  if (r.status() >= 400) logs.push(`HTTP ${r.status()} ${r.url()}`);
});
page.on('requestfailed', (r) =>
  logs.push(`reqfail ${r.url()} ${r.failure()?.errorText}`),
);

await page.goto(url, { waitUntil: 'networkidle2', timeout: 120000 });

if (waitSelector) {
  try {
    await page.waitForSelector(waitSelector, { timeout: 60000 });
  } catch {
    logs.push(`wait-selector timeout: ${waitSelector}`);
  }
}
if (waitGone) {
  try {
    await page.waitForFunction(
      (sel) => !document.querySelector(sel),
      { timeout: 60000 },
      waitGone,
    );
  } catch {
    logs.push(`wait-gone timeout: ${waitGone}`);
  }
}

await new Promise((r) => setTimeout(r, settleMs));

const info = await page.evaluate(() => {
  const c = document.querySelector('.explore-map canvas, .trackmap-map canvas');
  return {
    canvas: c ? { w: c.width, h: c.height } : null,
    state: document.querySelector('.map-state')?.textContent || '',
    title: document.title,
    scrollW: document.documentElement.scrollWidth,
    innerW: window.innerWidth,
  };
});

await page.screenshot({ path: out, fullPage: process.env.FULL_PAGE === '1' });
console.log(JSON.stringify({ out, info, logs: logs.slice(0, 20) }, null, 1));
await browser.close();