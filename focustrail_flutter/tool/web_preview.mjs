#!/usr/bin/env node
// Flutter Web 开发预览入口（W-1）：先确保探索页地球 WebView 预览包已构建，
// 再用固定 3.47.9 SDK 启动 `flutter run -d chrome`。
//
// 用法（在 focustrail_flutter/ 下）：
//   node tool/web_preview.mjs [flutter run 参数...]
//   node tool/web_preview.mjs --build-only   # 只重建地球 WebView 预览包
//
// 说明：地球 WebView 预览只在 Flutter Web debug 构建生效（kDebugMode）；
// 产物写到 web/globe_webview/（已 gitignore），不进入发布包逻辑。

import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, statSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const flutterRoot = path.resolve(here, '..');
const repoRoot = path.resolve(flutterRoot, '..');
const embedRoot = path.join(repoRoot, 'tools', 'globe-webview');
const outputDir = path.join(flutterRoot, 'web', 'globe_webview');
const isWindows = process.platform === 'win32';

const rawArgs = process.argv.slice(2);
const buildOnly = rawArgs.includes('--build-only');
const forwarded = rawArgs.filter((arg) => arg !== '--build-only');

function run(command, args, cwd) {
  const result = spawnSync(command, args, {
    cwd,
    stdio: 'inherit',
    shell: isWindows,
  });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

function latestMtime(target) {
  if (!existsSync(target)) return 0;
  const stat = statSync(target);
  if (!stat.isDirectory()) return stat.mtimeMs;
  let latest = 0;
  for (const entry of readdirSync(target)) {
    latest = Math.max(latest, latestMtime(path.join(target, entry)));
  }
  return latest;
}

function embedBuildNeeded() {
  const builtIndex = path.join(outputDir, 'index.html');
  if (!existsSync(builtIndex)) return true;
  const builtAt = statSync(builtIndex).mtimeMs;
  const inputs = [
    path.join(embedRoot, 'index.html'),
    path.join(embedRoot, 'package.json'),
    path.join(embedRoot, 'vite.config.ts'),
    path.join(embedRoot, 'src'),
  ];
  return inputs.some((input) => latestMtime(input) > builtAt);
}

function ensureEmbedBuilt() {
  if (!existsSync(path.join(embedRoot, 'package.json'))) {
    console.error(`[web_preview] 缺少 ${embedRoot}，跳过地球 WebView 预览包构建。`);
    return;
  }
  if (!embedBuildNeeded()) return;
  if (!existsSync(path.join(embedRoot, 'node_modules'))) {
    console.log('[web_preview] 安装 tools/globe-webview 依赖…');
    run('npm', ['install', '--no-audit', '--no-fund'], embedRoot);
  }
  console.log('[web_preview] 构建地球 WebView 预览包 → web/globe_webview/');
  run('npm', ['run', 'build'], embedRoot);
}

function resolveFlutter() {
  const exe = isWindows ? 'flutter.bat' : 'flutter';
  const candidates = [];
  if (process.env.FOCUSTRAIL_FLUTTER_SDK) {
    candidates.push(path.join(process.env.FOCUSTRAIL_FLUTTER_SDK, 'bin', exe));
  }
  candidates.push(
    path.join('D:', 'flutter-3.47.9', 'bin', exe),
    path.join(os.homedir(), 'flutter-3.47.9', 'bin', exe),
    path.join('C:', 'flutter-3.47.9', 'bin', exe),
  );
  for (const candidate of candidates) {
    if (existsSync(candidate)) return candidate;
  }
  return exe;
}

ensureEmbedBuilt();
if (buildOnly) process.exit(0);

const flutter = resolveFlutter();
const args = ['run', '-d', 'chrome', ...forwarded];
console.log(`[web_preview] ${flutter} ${args.join(' ')}`);
const result = spawnSync(isWindows ? `"${flutter}"` : flutter, args, {
  cwd: flutterRoot,
  stdio: 'inherit',
  shell: isWindows,
});
if (result.error) throw result.error;
process.exit(result.status ?? 1);
