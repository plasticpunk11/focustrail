// ADR-0012 确定性增量选测单测：node --test tool/changed_tests_test.mjs
import assert from 'node:assert/strict';
import test from 'node:test';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { getGoldenReachableTestFiles, selectChangedTests } from './changed_tests.mjs';

const flutterRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const goldenTests = [
  'test/golden/visual_baseline_test.dart',
  'test/golden/schedule_golden_test.dart',
  'test/golden/locale_golden_test.dart',
  'test/golden/globe_transition_golden_test.dart',
  'test/features/journal/passport_golden_test.dart',
];
const opts = { goldenTests };

test('part 文件改动能通过宿主库找到反向依赖测试', () => {
  const r = selectChangedTests(
    flutterRoot,
    ['focustrail_flutter/lib/shared/map/trail_map_layers.dart'],
    opts,
  );
  assert.equal(r.fallback, false);
  assert.ok(r.tests.some((t) => t.includes('map')));
  assert.ok(!r.tests.some((t) => t.includes('golden')));
});

test('test/helpers 改动传播到导入它的流程测试', () => {
  const r = selectChangedTests(
    flutterRoot,
    ['focustrail_flutter/test/helpers/app_harness.dart'],
    opts,
  );
  assert.equal(r.fallback, false);
  assert.ok(r.tests.length >= 10);
});

test('golden 与 manual 测试被显式排除', () => {
  const r = selectChangedTests(
    flutterRoot,
    ['focustrail_flutter/lib/l10n/arb/app_zh.arb'],
    opts,
  );
  assert.equal(r.fallback, false);
  assert.ok(!r.tests.some((t) => goldenTests.includes(t)));
  assert.ok(!r.tests.some((t) => t.includes('journal_visual_preview')));
  assert.deepEqual(r.i18nChecks, ['gen-l10n/pseudo 新鲜度 + i18n/check-content']);
});

test('未归类路径回退全量', () => {
  const r = selectChangedTests(flutterRoot, ['focustrail_flutter/pubspec.yaml'], opts);
  assert.equal(r.fallback, true);
});

test('双封顶输出文件数与用例数统计', () => {
  const r = selectChangedTests(
    flutterRoot,
    ['focustrail_flutter/lib/features/archive/ui/archive_view.dart'],
    opts,
  );
  assert.equal(r.fallback, false);
  assert.ok(r.stats.totalFiles > 0 && r.stats.totalCases > 0);
  assert.ok(r.stats.selectedFiles <= r.stats.totalFiles * 0.4);
  assert.ok(r.stats.selectedCases <= r.stats.totalCases * 0.35);
});

test('golden 可达 test 文件集为精确传递依赖', () => {
  const files = getGoldenReachableTestFiles(flutterRoot, goldenTests);
  assert.ok(files.length >= 5 && files.length <= 20);
  assert.ok(files.includes('test/helpers/app_harness.dart'));
  assert.ok(files.every((f) => f.startsWith('test/')));
});
