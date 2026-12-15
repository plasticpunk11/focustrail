import { mkdirSync } from 'node:fs';
import puppeteer from 'puppeteer-core';

const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const BASE = process.env.BASE || 'http://localhost:4173';
mkdirSync('.shots/p3', { recursive: true });

const browser = await puppeteer.launch({
  executablePath: exe,
  headless: 'new',
  args: ['--no-sandbox', '--window-size=1280,900'],
  defaultViewport: { width: 1280, height: 900 },
});
const out = {};

// A. 官网首页：导航「App 即将上架」（DownloadButton text）点击 → toast + 捕获 /api/track
{
  const page = await browser.newPage();
  const hits = [];
  page.on('request', (r) => {
    if (r.url().includes('/api/track')) hits.push(r.postData());
  });
  await page.goto(BASE + '/', { waitUntil: 'networkidle2', timeout: 60000 });
  const btn = await page.$('button.site-nav-soon');
  out.homeBtnFound = !!btn;
  if (btn) {
    await btn.click();
    await new Promise((r) => setTimeout(r, 600));
  }
  out.homeToast = await page.evaluate(() => {
    const t = document.querySelector('.app-toast');
    return t ? t.textContent : null;
  });
  out.homeTrackCount = hits.length;
  out.homeTrackSample = hits.slice(0, 1);
  await page.screenshot({ path: '.shots/p3/home-download-toast.png' });
  await page.close();
}

// B. 微信 UA 打开应用路线详情 → 顶栏下载图标 → 微信遮罩
{
  const page = await browser.newPage();
  await page.setUserAgent(
    'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.40 NetType/WIFI Language/zh_CN',
  );
  const hits = [];
  page.on('request', (r) => {
    if (r.url().includes('/api/track')) hits.push(r.postData());
  });
  await page.goto(BASE + '/app/routes/wugongshan-classic/', {
    waitUntil: 'domcontentloaded',
    timeout: 60000,
  });
  let btn = null;
  try {
    btn = await page.waitForSelector('.app-bar-right button', { timeout: 30000 });
  } catch {}
  out.appBtnFound = !!btn;
  if (btn) {
    await btn.click();
    await new Promise((r) => setTimeout(r, 600));
  }
  out.wechatGuide = await page.evaluate(() => {
    const g = document.querySelector('.wechat-guide');
    return g ? g.textContent.replace(/\s+/g, ' ').trim().slice(0, 140) : null;
  });
  out.wechatTrackCount = hits.length;
  out.wechatTrackSample = hits.slice(0, 1);
  await page.screenshot({ path: '.shots/p3/wechat-guide.png' });
  await page.close();
}

// C. 探索页顶栏下载按钮存在
{
  const page = await browser.newPage();
  await page.goto(BASE + '/app/explore/', { waitUntil: 'domcontentloaded', timeout: 60000 });
  let btn = null;
  try {
    btn = await page.waitForSelector('.app-explore-bar button.app-bar-btn', { timeout: 20000 });
  } catch {}
  out.exploreBtnFound = !!btn;
  await page.close();
}

console.log(JSON.stringify(out, null, 2));
await browser.close();