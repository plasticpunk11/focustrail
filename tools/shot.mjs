#!/usr/bin/env node
/**
 * 视觉自查截图：优先用本机 ego-browser（ego(lite)），回退系统 Chrome/Edge headless。
 *
 * 用法：
 *   npm run shot                                   # 探索页，移动端 430x932
 *   node tools/shot.mjs --desktop                  # 桌面视口
 *   node tools/shot.mjs --url "http://localhost:3000/?tab=explore" --out shots/explore.png
 *
 * 前提：dev server 已在 3000 端口运行（npm run dev）。
 */
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const args = process.argv.slice(2);
const getArg = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : fallback;
};

const url = getArg('url', 'http://localhost:3000/?tab=explore');
const outKey = getArg('out', 'explore.png');
const desktop = args.includes('--desktop');
const width = Number(getArg('width', desktop ? '1280' : '430'));
const height = Number(getArg('height', desktop ? '900' : '932'));
const waitSeconds = Number(getArg('wait', '3'));

const out = path.resolve('tools/.cache/shots', outKey);
fs.mkdirSync(path.dirname(out), { recursive: true });
const outPosix = out.split(path.sep).join('/');

try {
  const res = await fetch(url, { method: 'HEAD' });
  if (!res.ok && res.status !== 404) throw new Error(`HTTP ${res.status}`);
} catch {
  console.error(`shot: ${url} 不可达，请先运行 npm run dev`);
  process.exit(1);
}

function findEgo() {
  const candidates = [
    path.join(process.env.USERPROFILE || '', '.local', 'share', 'ego', 'active_version_dir', 'ego-browser.exe'),
    path.join(process.env.HOME || '', '.local', 'share', 'ego', 'active_version_dir', 'ego-browser'),
    'ego-browser',
    'ego-browser.exe',
  ];
  for (const c of candidates) {
    if (!c) continue;
    if (c.includes(path.sep) || c.startsWith('/')) {
      if (fs.existsSync(c)) return c;
      continue;
    }
    const r = spawnSync(c, ['--version'], { encoding: 'utf8' });
    if (r.status === 0) return c;
  }
  return null;
}

function shootWithEgo(ego) {
  const script = `
const task = await useOrCreateTaskSpace('focustrail shot');
await openOrReuseTab(${JSON.stringify(url)}, { wait: true, timeout: 25 });
await cdp('Emulation.setDeviceMetricsOverride', {
  width: ${width},
  height: ${height},
  deviceScaleFactor: 2,
  mobile: ${desktop ? 'false' : 'true'},
});
await wait(${waitSeconds});
await captureScreenshot(${JSON.stringify(outPosix)});
await cdp('Emulation.clearDeviceMetricsOverride', {});
cliLog('ok');
`;
  const res = spawnSync(ego, ['nodejs'], { input: script, encoding: 'utf8', timeout: 120000 });
  if (res.status === 0 && fs.existsSync(out)) {
    console.log(`shot [ego]: ${path.relative(process.cwd(), out)} (${fs.statSync(out).size} bytes)`);
    return true;
  }
  const msg = (res.stderr || res.stdout || '').split('\n').filter(Boolean).slice(-3).join(' | ');
  console.warn(`shot: ego-browser 失败，回退 Chrome${msg ? `（${msg}）` : ''}`);
  return false;
}

function shootWithChrome() {
  const browsers = [
    'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe',
    'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe',
    'C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe',
  ].filter((p) => fs.existsSync(p));
  if (!browsers.length) return false;

  const profile = path.join(process.env.TEMP || '/tmp', 'focustrail-shot-profile');
  const res = spawnSync(
    browsers[0],
    [
      '--headless=new',
      '--disable-gpu',
      '--enable-unsafe-swiftshader',
      '--hide-scrollbars',
      `--window-size=${width},${height}`,
      '--virtual-time-budget=12000',
      `--user-data-dir=${profile}`,
      `--screenshot=${out}`,
      url,
    ],
    { stdio: 'ignore' }
  );
  if (res.status === 0 && fs.existsSync(out)) {
    console.log(`shot [chrome]: ${path.relative(process.cwd(), out)} (${fs.statSync(out).size} bytes)`);
    return true;
  }
  return false;
}

const ego = findEgo();
const ok = (ego && shootWithEgo(ego)) || shootWithChrome();
if (!ok) {
  console.error('shot: 截图失败（ego-browser 与 Chrome 均不可用）');
  process.exit(1);
}