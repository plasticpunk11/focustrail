import { cpSync, mkdirSync, existsSync, readdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const webRoot = resolve(__dirname, '..');
const srcRoot = resolve(webRoot, '..', 'focustrail_flutter', 'assets', 'audio');
const outRoot = resolve(webRoot, 'public', 'audio');

for (const group of ['ambient', 'chimes']) {
  const src = resolve(srcRoot, group);
  const dst = resolve(outRoot, group);
  if (!existsSync(src)) {
    console.warn('[audio] missing', src);
    continue;
  }
  mkdirSync(dst, { recursive: true });
  for (const file of readdirSync(src)) {
    if (!file.endsWith('.ogg')) continue;
    cpSync(resolve(src, file), resolve(dst, file));
  }
  console.log('[audio]', group, 'copied');
}
console.log('[audio] done ->', outRoot);