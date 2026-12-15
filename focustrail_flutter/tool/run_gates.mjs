#!/usr/bin/env node
// P0-P11 gate runner (shadcn migration plan §10.1).
//
// Usage (from focustrail_flutter/):  node tool/run_gates.mjs [--skip-builds] [--skip-golden] [--smoke]
//
// - --smoke: daily UI/navigation check; runs the focused smoke tests and skips golden/builds.
// - --skip-golden: full non-golden suite, useful when only logic changed.
// - --skip-builds: full tests + golden, but no Web/Android build.
//
// - Runs all gates SEQUENTIALLY. Never run two `flutter test`/`build`
//   processes at once: concurrent runs contend on the .dart_tool build
//   lock and can hang a sibling run (observed 2026-11-26, P7).
// - Every step has its own timeout and writes a full log under
//   gates_log/. A hung step (e.g. `flutter test` stuck at "loading")
//   is killed at the timeout; the golden step retries ONCE on timeout.
// - Test/analyze steps pass --no-pub; pub-get runs first to keep
//   package_config consistent.

import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const flutterRoot = path.resolve(here, '..');
const logDir = path.join(flutterRoot, 'gates_log');
mkdirSync(logDir, { recursive: true });

const EXPECTED_VERSION = '3.47.9';
// SDK 根目录优先由 FOCUSTRAIL_FLUTTER_SDK 指定（与 use-flutter.ps1 同名，
// 换机可移植）；未设置才回退到本机默认路径。FLUTTER_BIN / DART_BIN 仍保留
// 为显式覆盖（走绝对路径的场景），但会被下面的版本预检拦下不匹配的 SDK。
const sdkRoot = process.env.FOCUSTRAIL_FLUTTER_SDK || 'D:/flutter-3.47.9';
const FLUTTER = process.env.FLUTTER_BIN || path.join(sdkRoot, 'bin', 'flutter.bat');
const DART = process.env.DART_BIN || path.join(sdkRoot, 'bin', 'dart.bat');

// ——— SDK 版本预检（P0-1）—————————————————————————————
// 目的：让"用错 SDK"在 0 步就失败，而不是跑到一半才发现缓存指纹分叉、
// 产生一次全量重编。只读 version.json（毫秒级），不启动 flutter（秒级）。
function readFrameworkVersion(flutterBin) {
  // <sdk>/bin/flutter.bat -> <sdk>/bin/cache/flutter.version.json
  const versionFile = path.join(path.dirname(flutterBin), 'cache', 'flutter.version.json');
  if (!existsSync(versionFile)) return null;
  try {
    return JSON.parse(readFileSync(versionFile, 'utf8')).frameworkVersion || null;
  } catch {
    return null;
  }
}

function preflight() {
  const failures = [];
  const fv = readFrameworkVersion(FLUTTER);
  if (!fv) {
    failures.push(`无法读取 SDK 版本文件（${path.join(path.dirname(FLUTTER), 'cache', 'flutter.version.json')}），请确认 FOCUSTRAIL_FLUTTER_SDK 指向完整安装的 3.47.9 SDK。`);
  } else if (!fv.startsWith(EXPECTED_VERSION)) {
    const hint = process.env.FOCUSTRAIL_FLUTTER_SDK
      ? `FOCUSTRAIL_FLUTTER_SDK 当前指向 ${process.env.FOCUSTRAIL_FLUTTER_SDK}（${fv}），请改为 ${EXPECTED_VERSION} SDK 根目录`
      : `请设置 FOCUSTRAIL_FLUTTER_SDK 指向 ${EXPECTED_VERSION} SDK 根目录，或用 tool/use-flutter.cmd`;
    failures.push(`FLUTTER 解析到 ${fv}，期望 ${EXPECTED_VERSION}。${hint}。`);
  }
  // dart.bat 必须与 flutter.bat 同属一个 SDK，否则 analyze/format 与 test 用不同工具链。
  const dartDir = path.dirname(DART).toLowerCase();
  const flutterDir = path.dirname(FLUTTER).toLowerCase();
  if (dartDir !== flutterDir) {
    failures.push(`DART 与 FLUTTER 来自不同目录（${path.dirname(DART)} vs ${path.dirname(FLUTTER)}），请统一 SDK。`);
  }
  // .dart_tool/version 是上次 pub get / build 写入的 SDK 指纹；不一致即会触发全量重编。
  const dotToolVersion = path.join(flutterRoot, '.dart_tool', 'version');
  if (existsSync(dotToolVersion)) {
    const cached = readFileSync(dotToolVersion, 'utf8').trim();
    if (cached && cached !== EXPECTED_VERSION) {
      failures.push(`.dart_tool/version=${cached}，期望 ${EXPECTED_VERSION}（缓存指纹会分叉；确认用对 SDK 后可删 .dart_tool 重建）。`);
    }
  }
  if (failures.length) {
    console.error('[run_gates] SDK 预检失败：');
    for (const f of failures) console.error('  - ' + f);
    process.exit(2);
  }
  console.log(`[run_gates] SDK 预检通过：${fv}（${path.dirname(FLUTTER)}）`);
}

preflight();

const skipBuilds = process.argv.includes('--skip-builds');
const skipGolden =
  process.argv.includes('--skip-golden') || process.argv.includes('--smoke');
const smoke = process.argv.includes('--smoke');
const smokeTests = [
  'test/core/widgets/bottom_nav_test.dart',
  'test/features/navigation_test.dart',
  'test/widget_test.dart',
];

const steps = [
  { name: 'pub-get', cmd: FLUTTER, args: ['pub', 'get'], timeoutMs: 180_000 },
  {
    name: 'format-check',
    cmd: DART,
    args: ['format', '--output=none', '--set-exit-if-changed', 'lib', 'test', 'tool'],
    timeoutMs: 180_000,
  },
  {
    name: 'analyze',
    cmd: FLUTTER,
    args: ['analyze', '--no-pub'],
    timeoutMs: 420_000,
  },
  {
    name: 'check-layers',
    cmd: DART,
    args: ['run', 'tool/check_layers.dart'],
    timeoutMs: 240_000,
  },
  {
    name: 'fn-scan',
    cmd: DART,
    args: ['run', 'tool/fn_scan.dart', '--max-lines=200'],
    timeoutMs: 120_000,
  },
  {
    name: 'tests',
    cmd: FLUTTER,
    args: smoke
      ? ['test', '--no-pub', ...smokeTests]
      : ['test', '--no-pub', '--exclude-tags', 'golden'],
    timeoutMs: 900_000,
  },
  ...(skipGolden
    ? []
    : [
        {
          name: 'golden',
          cmd: FLUTTER,
          args: ['test', '--no-pub', '--tags', 'golden'],
          timeoutMs: 900_000,
          retryOnTimeout: true,
        },
      ]),
];

if (!skipBuilds && !smoke) {
  steps.push(
    {
      name: 'build-web',
      cmd: FLUTTER,
      args: ['build', 'web', '--release'],
      timeoutMs: 1_800_000,
    },
    {
      name: 'build-apk',
      cmd: FLUTTER,
      args: ['build', 'apk', '--debug'],
      timeoutMs: 2_400_000,
    },
  );
}

function runStep(step) {
  const stepStartedAt = Date.now();
  return new Promise((resolve) => {
    const stamp = new Date().toISOString().replace(/[:.]/g, '-');
    const logFile = path.join(logDir, `${stamp}-${step.name}.log`);
    const fullCmd = [step.cmd, ...step.args]
      .map((part) => (part.includes(' ') ? `"${part}"` : part))
      .join(' ');
    const child = spawn('cmd.exe', ['/d', '/s', '/c', fullCmd], {
      cwd: flutterRoot,
    });

    let output = '';
    const collect = (chunk) => {
      output += chunk.toString();
    };
    child.stdout.on('data', collect);
    child.stderr.on('data', collect);

    let timedOut = false;
    const timer = setTimeout(() => {
      timedOut = true;
      output += `\n[run_gates] TIMEOUT after ${step.timeoutMs / 1000}s, killing process tree.\n`;
      spawn('taskkill', ['/pid', String(child.pid), '/T', '/F']);
    }, step.timeoutMs);

    child.on('exit', (code) => {
      clearTimeout(timer);
      output += `\n[run_gates] exit=${code}\n`;
      writeFileSync(logFile, output);
      const tail = output.split('\n').filter(Boolean).slice(-6).join('\n');
      resolve({
        code,
        timedOut,
        tail,
        logFile,
        elapsedMs: Date.now() - stepStartedAt,
      });
    });
  });
}

const results = [];
let aborted = false;
const startedAt = Date.now();

for (const step of steps) {
  let result = await runStep(step);
  if (result.timedOut && step.retryOnTimeout) {
    console.log(`[run_gates] ${step.name} timed out; retrying once...`);
    result = await runStep(step);
  }
  const ok = result.code === 0 && !result.timedOut;
  results.push({ name: step.name, ok });
  console.log(
    `\n=== ${step.name}: ${ok ? 'OK' : 'FAIL'} (exit=${result.code}${result.timedOut ? ', timed out' : ''}, ${(result.elapsedMs / 1000).toFixed(1)}s) ===`,
  );
  console.log(result.tail);
  console.log(`log: ${result.logFile}`);
  if (!ok) {
    // Fatal: later steps depend on earlier ones passing.
    aborted = true;
    break;
  }
}

const failed = results.filter((r) => !r.ok);
console.log(
  `\n[run_gates] ${
    failed.length === 0
      ? 'ALL GATES PASSED'
      : `FAILED: ${failed.map((r) => r.name).join(', ')}`
  } (${((Date.now() - startedAt) / 1000).toFixed(1)}s)`,
);
process.exitCode = failed.length === 0 ? 0 : 1;
