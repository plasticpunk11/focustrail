#!/usr/bin/env node
// 低内存本机的「本地快循环 + CI 全量」入口（ADR-0012 §2 降级路径）。
//
// 用法（仓库根）：
//   node tools/gate_loop.mjs            # 本地快循环：选测单测 + --fast（不触发 analyzer JIT）
//   node tools/gate_loop.mjs --plan     # 只打印确定性选测结果与影响面，不执行任何 Dart 进程
//   node tools/gate_loop.mjs --ci       # 触发 GitHub Actions flutter-ci.yml（全量 + golden + 覆盖率）
//   node tools/gate_loop.mjs --ci --watch  # 触发并等待 CI 结束
//   node tools/gate_loop.mjs --full     # 本地快循环 + 触发 CI

import { spawnSync } from 'node:child_process';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  getChangedFiles,
  selectChangedTests,
} from '../focustrail_flutter/tool/changed_tests.mjs';

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const flutterRoot = path.join(repoRoot, 'focustrail_flutter');
const goldenTests = [
  'test/golden/visual_baseline_test.dart',
  'test/golden/schedule_golden_test.dart',
  'test/golden/locale_golden_test.dart',
  'test/golden/globe_transition_golden_test.dart',
  'test/features/journal/passport_golden_test.dart',
];

function run(cmd, args, cwd) {
  console.log(`\n[gate_loop] $ ${cmd} ${args.join(' ')}`);
  const r = spawnSync(cmd, args, { cwd, stdio: 'inherit' });
  return r.status === 0;
}

function showPlan() {
  const files = getChangedFiles(repoRoot);
  const selection = selectChangedTests(flutterRoot, files, { goldenTests });
  if (selection.fallback) {
    console.log(`[gate_loop] --changed 回退全量：${selection.reason}`);
  } else {
    console.log(
      `[gate_loop] 确定性选测：${selection.tests.length} 文件 / 约 ${selection.stats.selectedCases} 用例` +
        `（${(selection.stats.fileRatio * 100).toFixed(1)}% 文件 / ${(selection.stats.caseRatio * 100).toFixed(1)}% 用例）`,
    );
    console.log(`[gate_loop] 排除 golden ${selection.goldenExcluded} / manual ${selection.manualExcluded}`);
    console.log('[gate_loop] 选中测试：');
    for (const t of selection.tests) console.log(`  - ${t}`);
  }
  console.log('[gate_loop] 全量与 golden 由 GitHub Actions 兜底。');
  return true;
}

function localFastLoop() {
  if (!run(process.execPath, ['tool/run_gates.mjs', '--fast'], flutterRoot)) {
    console.error('[gate_loop] 本地快循环失败（常见于可用内存不足/页面文件受限）；改用 CI 全量：node tools/gate_loop.mjs --ci');
    return false;
  }
  const freeMb = Math.round(os.freemem() / 1024 / 1024);
  if (freeMb >= 1536) {
    if (!run(process.execPath, ['--test', 'tool/changed_tests_test.mjs'], flutterRoot)) return false;
  } else {
    console.log(`[gate_loop] 可用内存 ${freeMb} MB（<1536 MB），跳过选测单测子进程，仅保留 --fast。`);
  }
  console.log('\n[gate_loop] 本地快循环通过。下一步：推送分支让 CI 跑全量 + golden。');
  return true;
}

function triggerCi(watch) {
  const branch =
    spawnSync('git', ['branch', '--show-current'], { cwd: repoRoot, encoding: 'utf8' }).stdout.trim() ||
    'HEAD';
  console.log(`\n[gate_loop] 触发 flutter-ci.yml（ref=${branch}）...`);
  const r = spawnSync(
    'gh',
    ['workflow', 'run', 'flutter-ci.yml', '--ref', branch],
    { cwd: repoRoot, encoding: 'utf8' },
  );
  if (r.status !== 0) {
    console.error(`[gate_loop] 触发失败：${r.stderr || r.stdout}`);
    return false;
  }
  console.log(`[gate_loop] 已触发：${(r.stdout || '').trim()}`);
  console.log('[gate_loop] 查看进度：gh run list --workflow=flutter-ci.yml --limit 3');
  if (watch) {
    return run('gh', ['run', 'watch', '--workflow=flutter-ci.yml'], repoRoot);
  }
  return true;
}

const args = process.argv.slice(2);
if (args.includes('--help')) {
  console.log('用法：node tools/gate_loop.mjs [--plan | --ci | --full] [--watch]');
  process.exit(0);
}
if (args.includes('--plan')) {
  process.exitCode = showPlan() ? 0 : 1;
} else if (args.includes('--ci')) {
  process.exitCode = triggerCi(args.includes('--watch')) ? 0 : 1;
} else if (args.includes('--full')) {
  process.exitCode = localFastLoop() && triggerCi(args.includes('--watch')) ? 0 : 1;
} else {
  process.exitCode = localFastLoop() ? 0 : 1;
}
