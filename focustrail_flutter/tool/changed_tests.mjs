// 确定性本地增量选测（ADR-0012）。
//
// 口径：显式「路径 → 文档化映射行」并集 ∪ import/part 图反向依赖闭包，
// 再按文件数 / 用例数双门限封顶；golden 与 manual 测试不进入选中集。
// CI 始终跑全量兜底；本模块只服务于 run_gates.mjs --changed。

import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';

const IMPORT_RE = /^\s*(?:import|export)\s+['"]([^'"]+)['"]/gm;
const PART_RE = /^\s*part\s+['"]([^'"]+)['"]/gm;
const TAG_RE = /@Tags\s*\(\s*<String>\[([^\]]*)\]/;
const TEST_CASE_RE = /^\s*test(?:Widgets)?\s*\(/gm;

// 与 docs/testing.md §2「改 X 跑哪些测试」逐行对应的显式路径规则。
// 顺序即优先级；命中多行时取并集。未命中任何规则一律回退全量（保守）。
const CATEGORY_RULES = [
  {
    id: 'i18n-arb',
    label: '内容 JSON/ARB（testing.md §2）',
    match: (p) => /^lib\/l10n\/(arb|generated)\//.test(p),
    tests: [
      'test/data/catalog_test.dart',
      'test/data/content_overlay_test.dart',
      'test/features/i18n_overflow_test.dart',
      'test/features/main_flow_i18n_test.dart',
      'test/features/home/home_i18n_test.dart',
    ],
    i18nChecks: true,
  },
  {
    id: 'content-json',
    label: '内容 JSON/ARB（testing.md §2）',
    match: (p) => /^assets\//.test(p),
    tests: [
      'test/data/catalog_test.dart',
      'test/data/content_overlay_test.dart',
      'test/features/i18n_overflow_test.dart',
      'test/features/explore/route_search_index_test.dart',
    ],
    i18nChecks: true,
  },
  {
    id: 'data-schema',
    label: 'data schema/迁移 | provider/数据入口（testing.md §2）',
    match: (p) => /^lib\/data\//.test(p),
    tests: ['test/data', 'test/app'],
  },
  {
    id: 'core-overlay',
    label: 'overlay（testing.md §2）',
    match: (p) => /^lib\/core\/(overlay|app_overlay)/.test(p),
    tests: [
      'test/core/overlay_controller_test.dart',
      'test/app/overlay_stage_test.dart',
      'test/features/navigation_test.dart',
    ],
  },
  {
    id: 'core-ui',
    label: 'app 壳/路由/主题（testing.md §2）',
    match: (p) => /^lib\/core\//.test(p),
    tests: [
      'test/core',
      'test/theme',
      'test/features/navigation_test.dart',
      'test/features/home/home_i18n_test.dart',
    ],
  },
  {
    id: 'shared-map',
    label: 'map/globe（testing.md §2）',
    match: (p) => /^lib\/shared\/map\//.test(p),
    tests: [
      'test/shared/map',
      'test/features/explore/globe',
      'test/features/explore/explore_flow_test.dart',
      'test/features/focus_session/focus_flow_test.dart',
    ],
  },
  {
    id: 'shared-other',
    label: 'shared 组件（testing.md §2）',
    match: (p) => /^lib\/shared\//.test(p),
    tests: ['test/shared'],
  },
  {
    id: 'app-shell',
    label: 'app 壳/路由/主题（testing.md §2）',
    match: (p) => /^lib\/app\//.test(p) || p === 'lib/main.dart',
    tests: [
      'test/app',
      'test/features/navigation_test.dart',
      'test/core/widgets/bottom_nav_test.dart',
      'test/theme/design_tokens_test.dart',
    ],
  },
  {
    // Dart 测试必须静态 import 被测代码；import/part 反向闭包已精确覆盖所有
    // 依赖该 domain 文件的测试（比「全量 test/domain」更精确且零漏判），
    // 因此这里不再叠加 domain 目录全量，避免大改动误触 40% 封顶。
    id: 'domain',
    label: 'domain 纯逻辑/模型（testing.md §2，由 import/part 闭包精确覆盖）',
    match: (p) => /^lib\/domain\//.test(p) || /^test\/domain\//.test(p),
    tests: [],
  },
];

// 各 feature 在 testing.md §2 中的附加映射（目录级映射由通用规则补齐）。
const FEATURE_EXTRAS = {
  archive: ['test/domain/archive_analytics_test.dart'],
  explore: ['test/shared/map', 'test/data/catalog_test.dart'],
  schedule: [
    'test/domain/recurrence_rule_test.dart',
    'test/domain/plan_occurrence_expander_test.dart',
    'test/domain/plan_item_split_test.dart',
    'test/domain/timeline_layout_test.dart',
    'test/domain/occurrence_packing_test.dart',
    'test/domain/quick_schedule_parser_test.dart',
    'test/domain/plan_reminder_planner_test.dart',
    'test/app/notification_bootstrap_test.dart',
  ],
  journal: ['test/domain/journal_*', 'test/data/journal_repository_test.dart'],
  party: ['test/shared/party_*_test.dart', 'test/domain/party_model_test.dart'],
  focus_session: [
    'test/domain/focus_timer_engine_test.dart',
    'test/domain/settlement_engine_test.dart',
    'test/domain/trek_progress_engine_test.dart',
    'test/data/focus_store_test.dart',
  ],
  settlement: [
    'test/domain/settlement_engine_test.dart',
    'test/shared/poster_actions_test.dart',
  ],
  settings: [
    'test/data/focus_store_test.dart',
    'test/data/focus_tag_archive_test.dart',
    'test/app/app_locale_test.dart',
  ],
  store: ['test/data/focus_store_test.dart'],
  onboarding: ['test/app/onboarding_host_test.dart', 'test/data/seed_test.dart'],
  home: ['test/features/navigation_test.dart'],
};

const FILE_CAP_RATIO = 0.4;
const CASE_CAP_RATIO = 0.35;

function listDartFiles(dir, out) {
  if (!existsSync(dir)) return;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, entry.name);
    if (entry.isDirectory()) listDartFiles(p, out);
    else if (entry.isFile() && entry.name.endsWith('.dart')) out.push(p);
  }
}

function resolveImport(fromFile, spec, flutterRoot) {
  if (spec.startsWith('package:focustrail_flutter/')) {
    return path.normalize(
      path.join(flutterRoot, 'lib', spec.slice('package:focustrail_flutter/'.length)),
    );
  }
  if (spec.startsWith('dart:') || spec.startsWith('package:')) return null;
  return path.normalize(path.resolve(path.dirname(fromFile), spec));
}

// 同时解析 import / export / part（仓库有 32 处 part 文件，缺 part 会断链）。
function buildImportGraph(flutterRoot) {
  const libFiles = [];
  const testFiles = [];
  listDartFiles(path.join(flutterRoot, 'lib'), libFiles);
  listDartFiles(path.join(flutterRoot, 'test'), testFiles);
  const imports = new Map();
  const reverse = new Map();
  const partOf = new Map();
  const libRoot = path.join(flutterRoot, 'lib');
  for (const file of [...libFiles, ...testFiles]) {
    const src = readFileSync(file, 'utf8');
    const set = new Set();
    for (const match of src.matchAll(IMPORT_RE)) {
      const resolved = resolveImport(file, match[1], flutterRoot);
      if (resolved && existsSync(resolved)) set.add(resolved);
    }
    for (const match of src.matchAll(PART_RE)) {
      const resolved = resolveImport(file, match[1], flutterRoot);
      if (resolved && existsSync(resolved)) {
        set.add(resolved);
        partOf.set(resolved, file);
      }
    }
    imports.set(file, set);
    for (const dep of set) {
      if (!reverse.has(dep)) reverse.set(dep, new Set());
      reverse.get(dep).add(file);
    }
  }
  return { libFiles, testFiles, imports, reverse, partOf, libRoot };
}

function toRel(flutterRoot, file) {
  return path.relative(flutterRoot, file).replace(/\\/g, '/');
}

function hasTag(file, tag) {
  const m = TAG_RE.exec(readFileSync(file, 'utf8'));
  return !!m && m[1].includes(`'${tag}'`);
}

function countCases(file) {
  return (readFileSync(file, 'utf8').match(TEST_CASE_RE) || []).length;
}

// golden 测试的传递依赖文件集合（lib 之外只需 test/ 中 11 个文件），
// 供 run_gates.mjs 精确计算 goldenFingerprint，避免普通测试文件改动白跑 golden。
export function getGoldenReachableTestFiles(flutterRoot, goldenTests) {
  const { imports } = buildImportGraph(flutterRoot);
  const seen = new Set();
  const queue = goldenTests.map((p) => path.join(flutterRoot, p));
  for (const f of queue) seen.add(f);
  while (queue.length) {
    const cur = queue.shift();
    for (const dep of imports.get(cur) ?? []) {
      if (seen.has(dep)) continue;
      seen.add(dep);
      queue.push(dep);
    }
  }
  return [...seen]
    .filter((f) => f.startsWith(path.join(flutterRoot, 'test')))
    .map((f) => toRel(flutterRoot, f))
    .sort();
}

export function getChangedFiles(repoRoot, changedFrom = null) {
  const run = (args) => {
    const r = spawnSync('git', args, { cwd: repoRoot, encoding: 'utf8' });
    return r.status === 0 ? r.stdout : '';
  };
  const paths = new Set();
  if (changedFrom) {
    for (const line of run(['diff', '--name-only', `${changedFrom}..HEAD`]).split('\n')) {
      if (line.trim()) paths.add(line.trim());
    }
  }
  for (const line of run(['status', '--porcelain']).split('\n')) {
    if (!line.trim()) continue;
    let p = line.slice(3).trim();
    if (p.includes(' -> ')) p = p.split(' -> ').pop();
    paths.add(p.replace(/^"|"$/g, ''));
  }
  for (const line of run(['diff', '--name-only', 'HEAD']).split('\n')) {
    if (line.trim()) paths.add(line.trim());
  }
  if (paths.size === 0) {
    for (const line of run(['diff', '--name-only', 'origin/master...HEAD']).split('\n')) {
      if (line.trim()) paths.add(line.trim());
    }
  }
  return [...paths];
}

function expandMapping(targets, allTestRel, selected, hits, label) {
  for (const target of targets) {
    const matched =
      target.endsWith('*')
        ? allTestRel.filter((t) => {
            const [dir, base] = target.split('*');
            return t.startsWith(dir) && path.basename(t).startsWith(base);
          })
        : allTestRel.filter((t) => t === target || t.startsWith(`${target}/`));
    if (matched.length === 0) continue;
    hits.push(`${label} → ${target}`);
    for (const m of matched) selected.add(m);
  }
}

export function selectChangedTests(flutterRoot, changedFiles, { goldenTests = [] } = {}) {
  const prefix = 'focustrail_flutter/';
  const rel = changedFiles
    .map((p) => (p.startsWith(prefix) ? p.slice(prefix.length) : p))
    .filter((p) => p.startsWith('lib/') || p.startsWith('test/') || p.startsWith('assets/'));

  if (rel.length === 0) {
    return { fallback: true, reason: '改动不落在 lib/、test/、assets/（如 pubspec/tool），回退全量' };
  }
  // 工具链/配置改动会影响所有测试的解释与运行，一律全量兜底。
  if (rel.some((p) => !/^lib\//.test(p) && !/^test\//.test(p) && !/^assets\//.test(p))) {
    return { fallback: true, reason: '命中构建配置或工具链路径，回退全量' };
  }

  const { libFiles, testFiles, imports, reverse, partOf, libRoot } = buildImportGraph(flutterRoot);
  const allTestRel = testFiles
    .filter((f) => f.endsWith('_test.dart'))
    .map((f) => toRel(flutterRoot, f));
  const allTestSet = new Set(allTestRel);
  const goldenExclude = new Set(goldenTests);
  const manualExclude = new Set();
  for (const f of testFiles) {
    if (!allTestSet.has(toRel(flutterRoot, f))) continue;
    if (hasTag(f, 'golden')) goldenExclude.add(toRel(flutterRoot, f));
    if (hasTag(f, 'manual')) manualExclude.add(toRel(flutterRoot, f));
  }

  const selected = new Set();
  const hits = [];
  const i18nChecks = new Set();
  let featureName = null;

  // 1. 显式映射并集
  for (const p of rel) {
    const rule = CATEGORY_RULES.find((r) => r.match(p));
    if (rule) {
      expandMapping(rule.tests, allTestRel, selected, hits, `${rule.id}(${p})`);
      if (rule.i18nChecks) i18nChecks.add('gen-l10n/pseudo 新鲜度 + i18n/check-content');
    }
    const fm = /^lib\/features\/([^/]+)\//.exec(p);
    if (fm) {
      const feature = fm[1];
      featureName = featureName && featureName !== feature ? 'multi' : feature;
      expandMapping([`test/features/${feature}`], allTestRel, selected, hits, `feature:${feature}(${p})`);
      for (const extra of FEATURE_EXTRAS[feature] ?? []) {
        expandMapping([extra], allTestRel, selected, hits, `feature:${feature}(${p})`);
      }
    }
    if (p.endsWith('_test.dart') && allTestSet.has(p)) {
      selected.add(p);
      hits.push(`changed-test → ${p}`);
    }
  }

  // 2. lib 反向依赖闭包（含 part 宿主）
  const changedLib = rel
    .filter(
      (p) =>
        p.startsWith('lib/') &&
        p.endsWith('.dart') &&
        existsSync(path.join(flutterRoot, p)),
    )
    .map((p) => path.normalize(path.join(flutterRoot, p)));
  const affectedLib = new Set(changedLib);
  const queue = [...changedLib];
  while (queue.length) {
    const cur = queue.shift();
    for (const dep of reverse.get(cur) ?? []) {
      if (!affectedLib.has(dep)) {
        affectedLib.add(dep);
        queue.push(dep);
      }
    }
    // part 文件被宿主库引用：改 part 等于改宿主库。
    const parent = partOf.get(cur);
    if (parent && !affectedLib.has(parent)) {
      affectedLib.add(parent);
      queue.push(parent);
    }
  }
  // 同时把宿主库新增的 part 纳入影响面（part 之间也共享库作用域）。
  for (const lib of [...affectedLib]) {
    if (!lib.startsWith(libRoot)) continue;
    const src = readFileSync(lib, 'utf8');
    for (const m of src.matchAll(PART_RE)) {
      const resolved = resolveImport(lib, m[1], flutterRoot);
      if (resolved && existsSync(resolved)) affectedLib.add(resolved);
    }
  }

  // 3. test/ 辅助文件（helpers/support/fixtures）的反向闭包
  const changedTestHelpers = rel
    .filter((p) => p.startsWith('test/') && p.endsWith('.dart') && !p.endsWith('_test.dart'))
    .map((p) => path.normalize(path.join(flutterRoot, p)));
  const affectedTests = new Set(changedTestHelpers);
  const testQueue = [...changedTestHelpers];
  while (testQueue.length) {
    const cur = testQueue.shift();
    for (const dep of reverse.get(cur) ?? []) {
      if (!dep.startsWith(path.join(flutterRoot, 'test'))) continue;
      if (!affectedTests.has(dep)) {
        affectedTests.add(dep);
        testQueue.push(dep);
      }
    }
  }
  for (const f of affectedTests) {
    const r = toRel(flutterRoot, f);
    if (allTestSet.has(r)) {
      selected.add(r);
      hits.push(`test-helper-closure → ${r}`);
    }
  }

  // 4. 受 lib 变化影响的测试文件
  for (const file of testFiles) {
    const relTest = toRel(flutterRoot, file);
    if (!allTestSet.has(relTest)) continue;
    for (const dep of imports.get(file) ?? []) {
      if (affectedLib.has(dep)) {
        selected.add(relTest);
        break;
      }
    }
  }
  if (affectedLib.size > 0) hits.push(`import/part 反向闭包：${affectedLib.size} 个 lib 文件`);

  // 5. golden / manual 隔离：它们走独立步骤或 CI，不混入非 Golden 测试步骤。
  for (const t of goldenExclude) selected.delete(t);
  for (const t of manualExclude) selected.delete(t);

  // 6. 双门限封顶（文件数 40% + 用例数 35%）
  const totalFiles = allTestRel.length;
  const totalCases = allTestRel.reduce((sum, t) => sum + countCases(path.join(flutterRoot, t)), 0);
  const selectedFiles = selected.size;
  const selectedCases = [...selected].reduce(
    (sum, t) => sum + countCases(path.join(flutterRoot, t)),
    0,
  );
  const stats = {
    totalFiles,
    selectedFiles,
    fileRatio: Number((selectedFiles / totalFiles).toFixed(3)),
    totalCases,
    selectedCases,
    caseRatio: Number((selectedCases / Math.max(totalCases, 1)).toFixed(3)),
  };
  if (selectedFiles === 0) {
    return { fallback: true, reason: '未匹配到非 Golden/非 Manual 测试', hits, stats, i18nChecks: [...i18nChecks] };
  }
  if (selectedFiles / totalFiles > FILE_CAP_RATIO) {
    return {
      fallback: true,
      reason: `选中文件 ${selectedFiles}/${totalFiles} 超过 ${FILE_CAP_RATIO * 100}% 封顶`,
      hits,
      stats,
      i18nChecks: [...i18nChecks],
    };
  }
  if (selectedCases / Math.max(totalCases, 1) > CASE_CAP_RATIO) {
    return {
      fallback: true,
      reason: `选中用例 ${selectedCases}/${totalCases} 超过 ${CASE_CAP_RATIO * 100}% 封顶`,
      hits,
      stats,
      i18nChecks: [...i18nChecks],
    };
  }

  return {
    fallback: false,
    feature: featureName,
    tests: [...selected].sort(),
    hits,
    stats,
    i18nChecks: [...i18nChecks],
    goldenExcluded: [...goldenExclude].length,
    manualExcluded: [...manualExclude].length,
  };
}
