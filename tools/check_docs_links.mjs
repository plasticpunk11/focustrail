// 检查现行文档（docs/**/*.md、AGENTS.md、**/README.md）中的相对 Markdown 链接。
// 忽略外链、纯锚点、代码块/行内代码与 HTML 注释；历史文档（docs/README.md §3/§4）与 KNOWN_BROKEN 放行。
// 用法：node tools/check_docs_links.mjs [--verbose]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

const SKIP_DIRS = new Set([
  '.git',
  'node_modules',
  'build',
  '.dart_tool',
  '.temp',
  'gates_log',
  '.box-agent-scratch',
  '.next',
  'out',
  'coverage',
  '.venv',
  '.capy',
]);

// 已知断链 allowlist：历史文档（docs/README.md §3/§4 标注）自动放行；
// 其他确需保留的断链按 { file, target } 登记（file 为仓库相对路径，target 为原文链接目标）。
const KNOWN_BROKEN = [
  // { file: 'docs/xxx.md', target: 'missing.md' },
];

const LINK_RE = /!?\[[^\]]*\]\(\s*(<[^>]+>|[^)\s]+)(?:\s+(?:"[^"]*"|'[^']*'))?\s*\)/g;

function toPosix(p) {
  return p.split(path.sep).join('/');
}

function walk(dir, out) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name.startsWith('.') && entry.name !== '.github') continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      if (SKIP_DIRS.has(entry.name)) continue;
      walk(full, out);
    } else if (entry.isFile()) {
      out.push(full);
    }
  }
}

function collectFiles() {
  const all = [];
  walk(root, all);
  const files = new Set();
  for (const file of all) {
    const rel = toPosix(path.relative(root, file));
    if (!rel.toLowerCase().endsWith('.md')) continue;
    if (
      rel === 'AGENTS.md' ||
      rel.startsWith('docs/') ||
      path.basename(file).toLowerCase() === 'readme.md'
    ) {
      files.add(file);
    }
  }
  return [...files].sort();
}

function stripInlineCode(line) {
  let out = '';
  let i = 0;
  while (i < line.length) {
    if (line[i] === '`') {
      let j = i;
      while (j < line.length && line[j] === '`') j++;
      const ticks = line.slice(i, j);
      const end = line.indexOf(ticks, j);
      if (end !== -1) {
        out += ' '.repeat(end + ticks.length - i);
        i = end + ticks.length;
        continue;
      }
    }
    out += line[i];
    i++;
  }
  return out;
}

function stripIgnoredLines(text) {
  const lines = text.split(/\r?\n/);
  const out = [];
  let fence = null;
  let inComment = false;
  for (const line of lines) {
    if (fence) {
      const close = line.match(/^ {0,3}(`{3,}|~{3,})[ \t]*$/);
      if (close && close[1][0] === fence.char && close[1].length >= fence.len) {
        fence = null;
      }
      out.push('');
      continue;
    }
    if (inComment) {
      if (line.includes('-->')) inComment = false;
      out.push('');
      continue;
    }
    const open = line.match(/^ {0,3}(`{3,}|~{3,})/);
    if (open) {
      fence = { char: open[1][0], len: open[1].length };
      out.push('');
      continue;
    }
    let cleaned = stripInlineCode(line);
    cleaned = cleaned.replace(/<!--[\s\S]*?-->/g, (m) => ' '.repeat(m.length));
    const commentStart = cleaned.indexOf('<!--');
    if (commentStart !== -1) {
      cleaned = cleaned.slice(0, commentStart);
      inComment = true;
    }
    out.push(cleaned);
  }
  return out;
}

function loadHistoricalDocs() {
  const readme = path.join(root, 'docs', 'README.md');
  const historical = new Set();
  if (!fs.existsSync(readme)) return historical;
  const lines = fs.readFileSync(readme, 'utf8').split(/\r?\n/);
  let inHistorical = false;
  for (const line of lines) {
    if (/^##\s+/.test(line)) {
      inHistorical = /^##\s+[34]\./.test(line);
      continue;
    }
    if (!inHistorical) continue;
    for (const match of line.matchAll(LINK_RE)) {
      let target = match[1];
      if (target.startsWith('<') && target.endsWith('>')) target = target.slice(1, -1);
      if (/^(https?:|mailto:|tel:|data:|#|\/\/)/i.test(target)) continue;
      const clean = target.split('#')[0].split('?')[0];
      if (!clean) continue;
      let decoded = clean;
      try {
        decoded = decodeURIComponent(clean);
      } catch {
        // 保留原始目标
      }
      const resolved = path.resolve(path.dirname(readme), decoded);
      historical.add(toPosix(path.relative(root, resolved)));
    }
  }
  return historical;
}

function isHistorical(rel, historical) {
  for (const entry of historical) {
    if (rel === entry || rel.startsWith(`${entry}/`)) return true;
  }
  return false;
}

const files = collectFiles();
const historical = loadHistoricalDocs();
const broken = [];
const allowed = [];
let linkCount = 0;

for (const file of files) {
  const rel = toPosix(path.relative(root, file));
  const lines = stripIgnoredLines(fs.readFileSync(file, 'utf8'));
  for (let i = 0; i < lines.length; i++) {
    for (const match of lines[i].matchAll(LINK_RE)) {
      let target = match[1];
      if (target.startsWith('<') && target.endsWith('>')) target = target.slice(1, -1);
      if (/^(https?:|mailto:|tel:|data:|#|\/\/)/i.test(target)) continue;
      const clean = target.split('#')[0].split('?')[0];
      if (!clean) continue;
      linkCount++;
      let decoded = clean;
      try {
        decoded = decodeURIComponent(clean);
      } catch {
        // 保留原始目标
      }
      const resolved = decoded.startsWith('/')
        ? path.join(root, decoded.slice(1))
        : path.resolve(path.dirname(file), decoded);
      if (fs.existsSync(resolved)) continue;
      const entry = { file: rel, line: i + 1, target };
      const known = KNOWN_BROKEN.some(
        (item) => item.file === rel && (item.target === undefined || item.target === target),
      );
      if (known || isHistorical(rel, historical)) {
        allowed.push(entry);
      } else {
        broken.push(entry);
      }
    }
  }
}

if (broken.length > 0) {
  console.error(
    `[docs-links] 发现 ${broken.length} 个断链（扫描 ${files.length} 个文件，${linkCount} 个相对链接）：`,
  );
  for (const item of broken) {
    console.error(`  ${item.file}:${item.line} -> ${item.target}`);
  }
  process.exit(1);
}

const allowedNote = allowed.length > 0 ? `（历史/已知断链放行 ${allowed.length} 个）` : '';
console.log(
  `[docs-links] 通过：扫描 ${files.length} 个文件，${linkCount} 个相对链接，0 断链${allowedNote}`,
);
if (process.argv.includes('--verbose')) {
  for (const item of allowed) {
    console.log(`  [allow] ${item.file}:${item.line} -> ${item.target}`);
  }
}
