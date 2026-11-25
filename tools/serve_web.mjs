#!/usr/bin/env node
/**
 * 极简静态服务器，用于本地预览 Flutter Web 产物（仅开发期）。
 * 用法：node tools/serve_web.mjs [root=build/web] [port=8090]
 */

import { createReadStream, existsSync, statSync } from 'node:fs';
import { extname, join, resolve } from 'node:path';
import { createServer } from 'node:http';

const root = resolve(process.argv[2] ?? 'focustrail_flutter/build/web');
const port = Number(process.argv[3] ?? 8090);

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff2': 'font/woff2',
  '.pbf': 'application/octet-stream',
};

createServer((request, response) => {
  const url = new URL(request.url ?? '/', `http://${request.headers.host}`);
  let path = decodeURIComponent(url.pathname);
  if (path.endsWith('/')) {
    path += 'index.html';
  }
  let file = join(root, path);
  if (!file.startsWith(root) || !existsSync(file) || statSync(file).isDirectory()) {
    response.writeHead(404).end('Not found');
    return;
  }
  response.writeHead(200, {
    'Content-Type': MIME[extname(file)] ?? 'application/octet-stream',
    'Cache-Control': 'no-store',
    'Cross-Origin-Opener-Policy': 'same-origin',
    'Cross-Origin-Embedder-Policy': 'credentialless',
  });
  createReadStream(file).pipe(response);
}).listen(port, () => {
  console.log(`[serve_web] http://localhost:${port}/  root=${root}`);
});