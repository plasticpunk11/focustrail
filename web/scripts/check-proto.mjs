import puppeteer from 'puppeteer-core';
const exe = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const proxy = process.env.SHOT_PROXY;
const args = ['--no-sandbox', '--use-gl=swiftshader', '--enable-webgl', '--ignore-gpu-blocklist'];
if (proxy) { args.push('--proxy-server=' + proxy); args.push('--proxy-bypass-list=localhost;127.0.0.1'); }
const b = await puppeteer.launch({ executablePath: exe, headless: 'new', args, defaultViewport: { width: 1280, height: 820 } });
const p = await b.newPage();
const errs = [];
p.on('pageerror', (e) => errs.push('PAGEERR ' + e.message));
p.on('console', (m) => { if (m.type() === 'error') errs.push('CONSOLE ' + m.text()); });
await p.goto('http://localhost:8899/design-demo/explore-ia-prototype.html', { waitUntil: 'domcontentloaded', timeout: 60000 }).catch((e) => errs.push('GOTO ' + e.message));
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
await wait(4500);

async function stat() {
  return p.evaluate(() => {
    const m = window.__map;
    const ids = ['routes-line', 'starts', 'ends', 'cluster-dot', 'cluster-count'];
    const o = { mode: document.getElementById('mode').textContent, zoom: m.getZoom().toFixed(2) };
    o.groupCaps = (window.__groups || []).length;
    o.layers = m.getStyle().layers.map((l) => l.id);
    ids.forEach((id) => {
      if (m.getLayer(id)) {
        let vis = 'visible';
        try { vis = m.getLayoutProperty(id, 'visibility') || 'visible'; } catch (e) {}
        o[id] = { vis: vis, n: m.queryRenderedFeatures({ layers: [id] }).length };
      } else { o[id] = 'none'; }
    });
    return o;
  });
}
async function view(z, c) { await p.evaluate((zz, cc) => window.__map.jumpTo({ zoom: zz, center: cc }), z, c); await wait(1500); }

const res = {};
await wait(800); res.z0 = await stat(); await p.screenshot({ path: '.shots/proto-z0.png' });
await view(6, [114.1, 27.5]); res.z1 = await stat(); await p.screenshot({ path: '.shots/proto-z1.png' });
await view(10, [114.1, 27.5]); res.z2 = await stat(); await p.screenshot({ path: '.shots/proto-z2.png' });
await p.evaluate(() => window.__select('wugongshan-classic')); await wait(1800); res.sel = await stat(); await p.screenshot({ path: '.shots/proto-sel.png' });

await p.evaluate(() => window.__select('tre-cime')); await wait(1800); res.loop = await stat(); await p.screenshot({ path: '.shots/proto-loop.png' });

console.log(JSON.stringify({ res, dbg: await p.evaluate(() => window.__dbg), errs: errs.slice(0, 10) }, null, 1));
await b.close();