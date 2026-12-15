import { mkdirSync, existsSync, writeFileSync, statSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';

const __dirname = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(__dirname, '..');
const fontDir = resolve(webRoot, 'public', 'fonts');
mkdirSync(fontDir, { recursive: true });

const PROXY = process.env.HTTPS_PROXY || process.env.https_proxy || '';
const UA =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36';

const families = [
  { css: 'Plus+Jakarta+Sans:wght@400;500;600;700;800', prefix: 'jakarta' },
  { css: 'JetBrains+Mono:wght@400;500;600', prefix: 'jetbrains' },
];

function curl(url) {
  const args = ['-fsSL', '--max-time', '30', '-A', UA];
  if (PROXY) args.push('-x', PROXY);
  args.push(url);
  return execFileSync('curl', args, { encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 });
}

function download(url, target) {
  const args = ['-fsSL', '--max-time', '60', '-o', target];
  if (PROXY) args.push('-x', PROXY);
  args.push(url);
  execFileSync('curl', args, { stdio: 'ignore' });
}

const cssBlocks = [];
let downloaded = 0;

try {
  for (const fam of families) {
    const css = curl(
      `https://fonts.googleapis.com/css2?family=${fam.css}&display=swap`,
    );
    const blocks = css.split('@font-face').slice(1);
    for (const block of blocks) {
      if (!/unicode-range:\s*U\+0000-00FF/.test(block)) continue;
      const weight = /font-weight:\s*(\d+)/.exec(block)?.[1];
      const url = /url\((https:[^)]+\.woff2)\)/.exec(block)?.[1];
      if (!weight || !url) continue;
      const file = `${fam.prefix}-${weight}.woff2`;
      const target = resolve(fontDir, file);
      if (!existsSync(target) || statSync(target).size < 4096) {
        download(url, target);
        downloaded += 1;
      }
      const familyName = fam.prefix === 'jakarta' ? 'Plus Jakarta Sans' : 'JetBrains Mono';
      cssBlocks.push(
        `@font-face{font-family:"${familyName}";font-style:normal;font-weight:${weight};font-display:swap;src:url("/fonts/${file}") format("woff2");unicode-range:U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD;}`,
      );
      console.log('[font]', file);
    }
  }
} catch (error) {
  console.warn('[font] download unavailable:', String(error?.message || error));
}

if (cssBlocks.length === 0) {
  if (existsSync(resolve(fontDir, 'fonts.css'))) {
    console.log('[font] using previously generated fonts.css');
    process.exit(0);
  }
  console.warn('[font] no self-hosted fonts generated; system font fallback will be used');
  process.exit(0);
}

writeFileSync(resolve(fontDir, 'fonts.css'), cssBlocks.join('\n') + '\n');
console.log(`[font] fonts.css written, downloaded ${downloaded}`);