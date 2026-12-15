import puppeteer from 'puppeteer-core';
const mobile = process.env.MOBILE === '1';
const width = mobile ? 430 : 1280;
const height = mobile ? 920 : 900;
const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const browser = await puppeteer.launch({
  executablePath: exe,
  headless: false,
  args: ['--no-sandbox','--disable-background-timer-throttling','--disable-renderer-backgrounding','--disable-backgrounding-occluded-windows','--window-position=0,0',`--window-size=${width},${height+120}`, ...(process.env.SHOT_PROXY?[`--proxy-server=${process.env.SHOT_PROXY}`]:[])],
  defaultViewport: { width, height, deviceScaleFactor: mobile?2:1, isMobile: mobile, hasTouch: mobile },
});
const page = await browser.newPage();
await page.bringToFront();
const wait = (ms)=>new Promise(r=>setTimeout(r,ms));
await page.goto('http://localhost:4173/explore/', { waitUntil: 'networkidle2', timeout: 120000 });
await page.waitForFunction(() => !document.querySelector('.map-state'), { timeout: 60000 }).catch(()=>null);
await wait(2500);
await page.click('.cap-filter');
await page.waitForSelector('.filter-sheet', { timeout: 10000 });
await wait(700);
await page.screenshot({ path: `.shots/p1/explore-${mobile?'m':'d'}-filter.png` });
console.log('ok', await page.evaluate(()=>document.querySelector('.filter-sheet')?.textContent?.slice(0,80)));
await browser.close();
