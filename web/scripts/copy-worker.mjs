import { copyFileSync, mkdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');
const src = resolve(root, 'node_modules/maplibre-gl/dist/maplibre-gl-worker.mjs');
const dstDir = resolve(root, 'public/maplibre');

mkdirSync(dstDir, { recursive: true });
copyFileSync(src, resolve(dstDir, 'maplibre-gl-worker.mjs'));
console.log('[copy-worker] maplibre-gl-worker.mjs -> public/maplibre/');