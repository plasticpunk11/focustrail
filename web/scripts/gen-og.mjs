import { readFileSync, mkdirSync, existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(__dirname, '..');
const outDir = resolve(webRoot, 'public', 'og');
mkdirSync(outDir, { recursive: true });

const CHROME =
  process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const DOMAIN = 'focustrail-web.pages.dev';

const routes = JSON.parse(readFileSync(resolve(webRoot, 'lib', 'data', 'routes.json'), 'utf8'));

const DIFFICULTY = ['轻松', '入门', '适中', '挑战', '极限'];

function difficultyLabel(d) {
  return DIFFICULTY[Math.min(Math.max((d || 1) - 1, 0), DIFFICULTY.length - 1)];
}
function formatKm(km) {
  const fixed = Number(km).toFixed(1);
  return fixed.endsWith('.0') ? fixed.slice(0, -2) : fixed;
}
function formatDuration(seconds) {
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.round((seconds % 3600) / 60);
  if (hours > 0) return `${hours} 小时${minutes ? ` ${minutes} 分` : ''}`;
  return `${minutes} 分钟`;
}
function focusSecondsForKm(km) {
  return (km * 1000) / 100 * 60;
}

function dataUriOf(absPath) {
  if (!existsSync(absPath)) return '';
  return `data:image/webp;base64,${readFileSync(absPath).toString('base64')}`;
}

function coverDataUri(id) {
  for (const size of [960, 480]) {
    const uri = dataUriOf(resolve(webRoot, 'public', 'img', 'routes', `${id}-${size}.webp`));
    if (uri) return uri;
  }
  return '';
}

function esc(str) {
  return String(str || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function buildHtml({ title, eyebrow, subtitle, metrics, cover }) {
  const titleSize = title.length > 16 ? 58 : title.length > 11 ? 68 : 78;
  const metricHtml = metrics.map((m) => `<span>${esc(m)}</span>`).join('<i></i>');
  return `<!doctype html><html><head><meta charset="utf-8"><style>
*{margin:0;padding:0;box-sizing:border-box}
html,body{width:1200px;height:630px;overflow:hidden}
.og{position:relative;width:1200px;height:630px;background:#0b0b0c;color:#fff;
  font-family:-apple-system,"Segoe UI","PingFang SC","Microsoft YaHei",sans-serif;overflow:hidden}
.og .bg{position:absolute;inset:0;width:100%;height:100%;object-fit:cover}
.og .scrim{position:absolute;inset:0;
  background:linear-gradient(108deg,rgba(11,11,12,0.92) 0%,rgba(11,11,12,0.66) 44%,rgba(11,11,12,0.12) 100%)}
.og .top{position:absolute;top:54px;left:64px;display:flex;align-items:center;gap:16px}
.og .mark{width:52px;height:52px;border-radius:14px;background:#fff;color:#0b0b0c;
  display:flex;align-items:center;justify-content:center;font-weight:800;font-size:28px}
.og .brand{font-size:30px;font-weight:750;letter-spacing:-0.01em}
.og .bottom{position:absolute;left:64px;right:64px;bottom:58px}
.og .eyebrow{font-family:ui-monospace,"SF Mono",monospace;font-size:20px;letter-spacing:0.14em;
  text-transform:uppercase;color:rgba(255,255,255,0.74);max-width:900px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.og h1{font-size:${titleSize}px;font-weight:800;line-height:1.05;letter-spacing:-0.025em;
  margin:16px 0 8px;max-width:960px}
.og .sub{font-family:ui-monospace,"SF Mono",monospace;font-size:20px;color:rgba(255,255,255,0.62);
  white-space:nowrap;overflow:hidden;text-overflow:ellipsis;max-width:900px}
.og .metrics{display:flex;align-items:center;gap:18px;margin-top:32px;font-size:22px;color:rgba(255,255,255,0.92)}
.og .metrics i{width:5px;height:5px;border-radius:50%;background:rgba(255,255,255,0.42);flex:0 0 auto}
.og .domain{position:absolute;right:64px;bottom:58px;font-family:ui-monospace,"SF Mono",monospace;
  font-size:18px;color:rgba(255,255,255,0.56)}
</style></head><body>
<div class="og">
  <img class="bg" src="${cover}">
  <div class="scrim"></div>
  <div class="top"><div class="mark">F</div><div class="brand">FocusTrail</div></div>
  <div class="bottom">
    <div class="eyebrow">${esc(eyebrow)}</div>
    <h1>${esc(title)}</h1>
    <div class="sub">${esc(subtitle)}</div>
    <div class="metrics">${metricHtml}</div>
  </div>
  <div class="domain">${DOMAIN}</div>
</div></body></html>`;
}

async function main() {
  let puppeteer;
  try {
    puppeteer = (await import('puppeteer-core')).default;
  } catch (e) {
    console.warn('[og] puppeteer-core unavailable, skip:', e?.message || e);
    return;
  }
  if (!existsSync(CHROME)) {
    console.warn('[og] Chrome not found at', CHROME, '— skip OG generation');
    return;
  }

  let browser;
  try {
    browser = await puppeteer.launch({
      executablePath: CHROME,
      headless: 'new',
      args: ['--no-sandbox', '--hide-scrollbars', '--force-color-profile=srgb'],
      defaultViewport: { width: 1200, height: 630, deviceScaleFactor: 1 },
    });
  } catch (e) {
    console.warn('[og] launch failed, skip:', e?.message || e);
    return;
  }

  const page = await browser.newPage();
  let count = 0;

  async function shoot(name, html) {
    await page.setContent(html, { waitUntil: 'load' });
    await page.evaluate(async () => {
      await document.fonts.ready;
      await Promise.all(
        Array.from(document.images).map((img) =>
          img.decode ? img.decode().catch(() => {}) : Promise.resolve(),
        ),
      );
    });
    await page.screenshot({ path: resolve(outDir, `${name}.png`), type: 'png' });
    count += 1;
  }

  for (const route of routes) {
    const metrics = [
      `${formatKm(route.distanceKm)} km 真实长度`,
      `难度 · ${difficultyLabel(route.difficulty)}`,
      `全程 ${formatDuration(focusSecondsForKm(route.distanceKm))}专注`,
    ];
    const eyebrow = [route.region, ...(route.themes || [])].filter(Boolean).join(' · ');
    await shoot(
      route.id,
      buildHtml({
        title: route.name,
        eyebrow,
        subtitle: route.englishName || '',
        metrics,
        cover: coverDataUri(route.id),
      }),
    );
  }

  const heroCover = (() => {
    for (const name of ['hero-3d.webp']) {
      const uri = dataUriOf(resolve(webRoot, 'public', 'img', name));
      if (uri) return uri;
    }
    return coverDataUri(routes[0]?.id);
  })();
  await shoot(
    'default',
    buildHtml({
      title: '用专注走完一段真实山脊',
      eyebrow: 'FocusTrail · 免下载体验',
      subtitle: 'Focus on a real mountain ridge',
      metrics: ['36 条真实路线', '真 3D 地形', '点击即开 · 免下载'],
      cover: heroCover,
    }),
  );

  await browser.close();
  console.log(`[og] generated ${count} cards -> public/og/`);
}

main().catch((e) => {
  console.warn('[og] unexpected error, skip:', e?.message || e);
});