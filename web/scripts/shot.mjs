import puppeteer from 'puppeteer-core';

const url = process.argv[2] || 'http://localhost:4173/experience/';
const out = process.argv[3] || '.shots/exp.png';
const headless = process.env.HEADLESS === '1' ? 'new' : false;
const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const proxy = process.env.SHOT_PROXY;
const args = ['--no-sandbox', '--window-size=1280,900'];
if (proxy) args.push('--proxy-server=' + proxy);

const browser = await puppeteer.launch({
  executablePath: exe,
  headless,
  args,
  defaultViewport: { width: 1280, height: 900, deviceScaleFactor: 1 },
});
const page = await browser.newPage();
const logs = [];
page.on('console', (m) => logs.push(`console:${m.type()}:${m.text()}`));
page.on('pageerror', (e) => logs.push(`pageerror:${e.message}`));
page.on('response', (r) => {
  if (r.status() >= 400) logs.push(`HTTP ${r.status()} ${r.url()}`);
});
page.on('requestfailed', (r) => logs.push(`reqfail ${r.url()} ${r.failure()?.errorText}`));

await page.goto(url, { waitUntil: 'networkidle2', timeout: 90000 });

let ready = false;
try {
  await page.waitForFunction(() => !document.querySelector('.ft-state'), { timeout: 90000 });
  ready = true;
} catch {
  logs.push('wait-ready timeout');
}
await new Promise((r) => setTimeout(r, 6000));

const fallback = await page.evaluate(() => {
  const s = document.querySelector('.ft-state');
  return s ? s.textContent : '';
});
const canvasInfo = await page.evaluate(() => {
  const c = document.querySelector('.ft-map canvas');
  return c ? { found: true, w: c.width, h: c.height } : { found: false };
});
const prog = await page.evaluate(() => {
  const b = document.querySelector('.ft-meta .ft-mono');
  return b ? b.textContent : '';
});

await page.screenshot({ path: out });
console.log(JSON.stringify({ ready, fallback, canvasInfo, prog, logs }, null, 1));
await browser.close();