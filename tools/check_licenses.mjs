// 第三方许可清单校验（B9a）。
// 1. Flutter 直接运行时依赖、web/server 直接依赖必须在 THIRD_PARTY_NOTICES.md 登记；
// 2. assets/fonts 与 assets/journal/fonts 的每个字体文件必须有对应 OFL 许可证文本。
// 用法：node tools/check_licenses.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const flutterRoot = path.join(root, 'focustrail_flutter');
const noticesPath = path.join(flutterRoot, 'THIRD_PARTY_NOTICES.md');
const errors = [];

function readText(file) {
  if (!fs.existsSync(file)) {
    errors.push(`缺少文件：${path.relative(root, file)}`);
    return '';
  }
  return fs.readFileSync(file, 'utf8');
}

function readJson(file) {
  const text = readText(file);
  if (!text) return {};
  try {
    return JSON.parse(text);
  } catch (error) {
    errors.push(`JSON 解析失败：${path.relative(root, file)}：${error.message}`);
    return {};
  }
}

const notices = readText(noticesPath);

// ---- 1. 依赖登记 ----
const pubspec = readText(path.join(flutterRoot, 'pubspec.yaml'));
const flutterDeps = [];
let inDeps = false;
for (const line of pubspec.split(/\r?\n/)) {
  if (/^dependencies:/.test(line)) {
    inDeps = true;
    continue;
  }
  if (/^[a-z_]+:/.test(line)) inDeps = false;
  if (!inDeps) continue;
  const match = line.match(/^ {2}([a-z0-9_]+):/);
  if (match) flutterDeps.push(match[1]);
}

const sdkDeps = new Set(['flutter', 'flutter_localizations']);
const requiredDeps = [
  ...flutterDeps.filter((name) => !sdkDeps.has(name)).map((name) => ({ name, source: 'focustrail_flutter/pubspec.yaml' })),
];

const webPkg = readJson(path.join(root, 'web', 'package.json'));
for (const name of Object.keys(webPkg.dependencies ?? {})) {
  requiredDeps.push({ name, source: 'web/package.json' });
}
for (const name of Object.keys(webPkg.devDependencies ?? {})) {
  requiredDeps.push({ name, source: 'web/package.json (dev)' });
}

const serverPkg = readJson(path.join(root, 'server', 'route_proxy', 'package.json'));
for (const name of Object.keys(serverPkg.dependencies ?? {})) {
  requiredDeps.push({ name, source: 'server/route_proxy/package.json' });
}
for (const name of Object.keys(serverPkg.devDependencies ?? {})) {
  requiredDeps.push({ name, source: 'server/route_proxy/package.json (dev)' });
}

const missingDeps = [];
for (const { name, source } of requiredDeps) {
  if (!notices.includes(`\`${name}\``)) {
    missingDeps.push(`${name}（${source}）`);
  }
}
if (missingDeps.length > 0) {
  errors.push(`THIRD_PARTY_NOTICES.md 未登记以下直接依赖：\n  - ${missingDeps.join('\n  - ')}`);
}

// ---- 2. 字体许可证 ----
function checkFonts(dir) {
  if (!fs.existsSync(dir)) return;
  const files = fs.readdirSync(dir);
  const licenseFiles = files.filter((name) => /^OFL-.*\.txt$/i.test(name));
  const ttfFiles = files.filter((name) => /\.(ttf|otf)$/i.test(name));
  for (const ttf of ttfFiles) {
    const family = ttf.replace(/\.(ttf|otf)$/i, '').split('-')[0];
    const candidates = [family];
    if (/^NotoSans(JP|TC)$/i.test(family)) candidates.push('NotoSansSC');
    if (/^NotoSerif(JP|TC)$/i.test(family)) candidates.push('NotoSerifSC');
    const hasLicense = candidates.some((candidate) =>
      licenseFiles.some((license) => license.toLowerCase() === `ofl-${candidate.toLowerCase()}.txt`),
    );
    if (!hasLicense) {
      errors.push(`${path.relative(root, path.join(dir, ttf))} 缺少对应 OFL 许可证文本（期望 OFL-${family}.txt）`);
    }
  }
}

checkFonts(path.join(flutterRoot, 'assets', 'fonts'));
checkFonts(path.join(flutterRoot, 'assets', 'journal', 'fonts'));

if (errors.length > 0) {
  console.error('[licenses] 失败：');
  for (const error of errors) console.error(`  - ${error}`);
  process.exit(1);
}

console.log(
  `[licenses] 通过：${requiredDeps.length} 个直接依赖已登记；字体 OFL 文本齐全`,
);
