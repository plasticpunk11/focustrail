import puppeteer from 'puppeteer-core';
const mobile = process.env.MOBILE === '1';
const width = mobile ? 430 : 1280;
const height = mobile ? 920 : 900;
const tag = mobile ? 'm' : 'd';
const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const browser = await puppeteer.launch({ executablePath: exe, headless: false, args: ['--no-sandbox','--disable-background-timer-throttling','--disable-renderer-backgrounding','--disable-backgrounding-occluded-windows','--window-position=0,0',`--window-size=${width},${height+120}`, ...(process.env.SHOT_PROXY?[`--proxy-server=${process.env.SHOT_PROXY}`]:[])], defaultViewport:{width,height,deviceScaleFactor:mobile?2:1,isMobile:mobile,hasTouch:mobile} });
const page = await browser.newPage(); await page.bringToFront();
const logs=[]; page.on('pageerror',e=>logs.push('pageerror:'+e.message)); page.on('console',m=>{if(m.type()==='error')logs.push('console:'+m.text())}); page.on('response',r=>{if(r.status()>=400)logs.push('HTTP '+r.status()+' '+r.url())});
const wait=ms=>new Promise(r=>setTimeout(r,ms));
await page.goto('http://localhost:4173/app/focus/wugongshan-classic/', { waitUntil:'networkidle2', timeout:120000 });
await wait(1500);
await page.click('.cfg-cta .btn');
await wait(Number(process.env.MAP_WAIT||14000));
await page.screenshot({ path: `.shots/p1/p2-focus-${tag}.png` });
const t1 = await page.evaluate(()=>document.querySelector('.focus-timer')?.textContent||'');
// switch 60x and advance
const speedBtn = await page.$('.focus-speed');
if (speedBtn) { await speedBtn.click(); await wait(7000); }
await page.screenshot({ path: `.shots/p1/p2-focus-${tag}-progress.png` });
const t2 = await page.evaluate(()=>({timer:document.querySelector('.focus-timer')?.textContent||'', line:document.querySelector('.focus-line')?.textContent||'', mapStatus: document.querySelector('.focus-map-state')?.textContent||''}));
// end -> confirm -> settlement
await page.click('.focus-actions .btn-primary');
await wait(600);
const modal = await page.$('.focus-modal');
if (modal) { await page.check?.('.focus-modal'); await page.click('.focus-modal-actions .btn-primary'); }
await wait(2500);
const url = page.url();
await page.screenshot({ path: `.shots/p1/p2-settlement-${tag}.png`, fullPage: true });
console.log(JSON.stringify({ t1, t2, url, logs: logs.slice(0,15) }, null, 1));
await browser.close();
