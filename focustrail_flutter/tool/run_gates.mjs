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
import { mkdirSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const flutterRoot = path.resolve(here, '..');
const logDir = path.join(flutterRoot, 'gates_log');
mkdirSync(logDir, { recursive: true });

const FLUTTER = process.env.FLUTTER_BIN || 'D:/flutter-3.47.9/bin/flutter.bat';
const DART = process.env.DART_BIN || 'D:/flutter-3.47.9/bin/dart.bat';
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
