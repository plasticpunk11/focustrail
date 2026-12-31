#!/usr/bin/env node
/**
 * 探索页 3D 地球交互基准（第一性原理计划 Phase 0.4）：
 * 在 release 构建上按「视口 × DPR × 场景」测 rAF 帧时间与 JS 堆，补齐 B6
 * 只测了静置 rAF、没有拖动/缩放与高 DPR 的缺口。
 *
 * 场景：
 *   - idle  ：静置 `seconds`（POC 为连续出帧；产品壳层在按需渲染下应接近 0 帧）
 *   - drag  ：合成鼠标按下 → 圆弧拖动 `seconds` → 抬起
 *   - wheel ：合成滚轮缩放 `seconds`
 *
 * 用法：
 *   node tools/benchmark-globe-interaction.mjs \
 *     [--url http://127.0.0.1:8899/] \
 *     [--out docs/globe-baseline/b7/perf/interaction.json] \
 *     [--seconds 5] [--scenarios idle,drag,wheel] \
 *     [--viewports desktop_1440x900@1,desktop_1440x900@2,desktop_1920x1080@1.5,mobile_390x844@3] \
 *     [--profile D:/Temp/globe-chrome-profile] [--no-warmup]
 *
 * 说明：与 `benchmark-globe-scene.mjs` 同一浏览器参数（ANGLE D3D11、无头、
 * 同 GPU 口径）；拖拽/滚轮走 Chrome DevTools 输入通道，与真实指针事件同路径。
 */
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};
const hasFlag = (name) => args.includes(`--${name}`);
const baseUrl = getArg('url', 'http://127.0.0.1:8899/');
const outPath = path.resolve(
  REPO_ROOT,
  getArg('out', 'docs/globe-baseline/b7/perf/interaction.json'),
);
const seconds = Number(getArg('seconds', '5'));
const profileDir = getArg('profile', '');
const chromePath = getArg('chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe');
const scenarioNames = getArg('scenarios', 'idle,drag,wheel')
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);
const viewportSpecs = getArg(
  'viewports',
  'desktop_1440x900@1,desktop_1440x900@2,desktop_1920x1080@1.5,mobile_390x844@3',
)
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean)
  .map((spec) => {
    const [name, dpr] = spec.split('@');
    const m = /(\d+)x(\d+)$/.exec(name);
    if (!m) {
      console.error(`bad viewport spec: ${spec}`);
      process.exit(2);
    }
    const width = Number(m[1]);
    const height = Number(m[2]);
    return {
      name: `${name}@${dpr || '1'}`,
      width,
      height,
      dpr: Number(dpr || '1'),
      isMobile: width < 600,
    };
  });

const puppeteer = createRequire(path.join(REPO_ROOT, 'package.json'))('puppeteer-core');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function pick(sorted, q) {
  if (!sorted.length) return 0;
  return sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * q))];
}

function summarize(stamps) {
  const sorted = [...stamps].sort((a, b) => a - b);
  const sum = stamps.reduce((a, b) => a + b, 0);
  return {
    count: stamps.length,
    avgMs: stamps.length ? sum / stamps.length : 0,
    p50Ms: pick(sorted, 0.5),
    p95Ms: pick(sorted, 0.95),
    p99Ms: pick(sorted, 0.99),
    maxMs: sorted[sorted.length - 1] ?? 0,
    over16_7: stamps.filter((x) => x > 16.7).length,
    over33_3: stamps.filter((x) => x > 33.3).length,
  };
}

const browser = await puppeteer.launch({
  executablePath: chromePath,
  headless: true,
  args: [
    '--no-sandbox',
    '--disable-setuid-sandbox',
    '--disable-dev-shm-usage',
    '--enable-gpu',
    '--ignore-gpu-blocklist',
    '--use-angle=d3d11',
    '--enable-webgl',
    '--no-proxy-server',
    '--window-size=1440,900',
  ],
  ...(profileDir ? { userDataDir: profileDir } : {}),
});

function waitReady(page) {
  return page.waitForFunction(
    () => window.__globePoc && window.__globePoc.ready === true,
    { timeout: 240000, polling: 250 },
  );
}

async function openPage() {
  const page = await browser.newPage();
  page.setDefaultNavigationTimeout(240000);
  page.on('console', (m) => {
    const text = m.text();
    if (text.includes('[globe-timing]') && text.includes('first-frame')) {
      console.log('[console]', text);
    }
  });
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  await waitReady(page);
  return page;
}

async function measureRaf(page, ms) {
  return page.evaluate(
    (ms) =>
      new Promise((resolve) => {
        const stamps = [];
        const start = performance.now();
        const end = start + ms;
        let prev = null;
        function tick(now) {
          if (prev !== null) stamps.push(now - prev);
          prev = now;
          if (now < end) {
            requestAnimationFrame(tick);
          } else {
            resolve(stamps);
          }
        }
        requestAnimationFrame(tick);
      }),
    ms,
  );
}

async function pocFrames(page) {
  return page.evaluate(() =>
    window.__globePoc && typeof window.__globePoc.frames === 'number'
      ? window.__globePoc.frames
      : null,
  );
}

async function dragFor(page, ms, width, height) {
  const cx = width / 2;
  const cy = height / 2;
  const radius = Math.min(width, height) * 0.22;
  await page.mouse.move(cx, cy);
  await page.mouse.down();
  const start = Date.now();
  let t = 0;
  while (Date.now() - start < ms) {
    t += 1;
    const a = t * 0.05;
    await page.mouse.move(cx + Math.cos(a) * radius, cy + Math.sin(a) * radius, {
      steps: 1,
    });
    await sleep(8);
  }
  await page.mouse.up();
}

async function wheelFor(page, ms) {
  const start = Date.now();
  let i = 0;
  while (Date.now() - start < ms) {
    const deltaY = Math.sin(i * 0.15) > 0 ? -120 : 120;
    await page.mouse.wheel({ deltaY });
    i += 1;
    await sleep(24);
  }
}

const result = {
  generatedAt: new Date().toISOString(),
  url: baseUrl,
  seconds,
  profile: profileDir || null,
  scenarios: scenarioNames,
  viewports: {},
};

try {
  if (!hasFlag('no-warmup')) {
    const warm = await openPage();
    await sleep(1000);
    await warm.close();
  }
  const page = await openPage();
  const info = await page.evaluate(() => {
    const c = document.createElement('canvas');
    const gl = c.getContext('webgl2') || c.getContext('webgl');
    let renderer = null;
    if (gl) {
      const ext = gl.getExtension('WEBGL_debug_renderer_info');
      renderer = ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
    }
    return {
      webgl2: !!gl,
      renderer,
      userAgent: navigator.userAgent,
      hardwareConcurrency: navigator.hardwareConcurrency,
    };
  });
  result.info = info;

  for (const vp of viewportSpecs) {
    await page.setViewport({
      width: vp.width,
      height: vp.height,
      deviceScaleFactor: vp.dpr,
      isMobile: vp.isMobile,
      hasTouch: vp.isMobile,
    });
    await waitReady(page);
    await sleep(1200);
    const entry = { viewport: vp, scenarios: {} };

    for (const scenario of scenarioNames) {
      const framesBefore = await pocFrames(page);
      let stamps;
      if (scenario === 'idle') {
        stamps = await measureRaf(page, seconds * 1000);
      } else if (scenario === 'drag') {
        const rafPromise = measureRaf(page, seconds * 1000);
        await dragFor(page, seconds * 1000, vp.width, vp.height);
        stamps = await rafPromise;
      } else if (scenario === 'wheel') {
        const rafPromise = measureRaf(page, seconds * 1000);
        await wheelFor(page, seconds * 1000, vp.width, vp.height);
        stamps = await rafPromise;
      } else {
        console.error(`unknown scenario: ${scenario}`);
        process.exit(2);
      }
      await sleep(400);
      const framesAfter = await pocFrames(page);
      const raf = summarize(stamps);
      const memory = await page.evaluate(() =>
        performance.memory
          ? {
              usedJSHeapSize: performance.memory.usedJSHeapSize,
              totalJSHeapSize: performance.memory.totalJSHeapSize,
              jsHeapSizeLimit: performance.memory.jsHeapSizeLimit,
            }
          : null,
      );
      entry.scenarios[scenario] = {
        raf,
        memory,
        sceneFrames: framesBefore == null || framesAfter == null ? null : framesAfter - framesBefore,
      };
      console.log(
        `[${vp.name}/${scenario}] avg=${raf.avgMs.toFixed(2)} p50=${raf.p50Ms.toFixed(2)} ` +
          `p95=${raf.p95Ms.toFixed(2)} p99=${raf.p99Ms.toFixed(2)} max=${raf.maxMs.toFixed(2)} ` +
          `frames=${raf.count} sceneFrames=${framesBefore == null ? 'n/a' : framesAfter - framesBefore} ` +
          `heap=${memory ? (memory.usedJSHeapSize / 1048576).toFixed(1) + 'MB' : 'n/a'}`,
      );
    }
    result.viewports[vp.name] = entry;
  }

  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, JSON.stringify(result, null, 2));
  console.log(`[done] ${outPath}`);
} finally {
  await browser.close();
}
