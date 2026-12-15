import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import { resolve, extname, join, normalize } from 'node:path';
import { dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const outDir = resolve(__dirname, '..', 'out');
const port = Number(process.env.PORT || 4173);

const types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.cjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.webp': 'image/webp',
  '.avif': 'image/avif',
  '.woff2': 'font/woff2',
  '.woff': 'font/woff',
  '.map': 'application/json',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.txt': 'text/plain; charset=utf-8',
  '.xml': 'application/xml',
};

createServer(async (req, res) => {
  try {
    const urlPath = decodeURIComponent((req.url || '/').split('?')[0]);
    let fp = normalize(join(outDir, urlPath));
    if (!fp.startsWith(outDir)) {
      res.writeHead(403);
      res.end('forbidden');
      return;
    }
    let s = null;
    try {
      s = await stat(fp);
    } catch {
      s = null;
    }
    if (s && s.isDirectory()) {
      fp = join(fp, 'index.html');
    } else if (!s) {
      const candidates = fp.endsWith('/')
        ? [fp + 'index.html']
        : [fp + '.html', join(fp, 'index.html')];
      let found = false;
      for (const c of candidates) {
        try {
          await stat(c);
          fp = c;
          found = true;
          break;
        } catch {}
      }
      if (!found) {
        res.writeHead(404, { 'content-type': 'text/plain; charset=utf-8' });
        res.end('404 not found');
        return;
      }
    }
    const data = await readFile(fp);
    res.writeHead(200, {
      'content-type': types[extname(fp).toLowerCase()] || 'application/octet-stream',
      'cache-control': 'no-cache',
    });
    res.end(data);
  } catch (e) {
    res.writeHead(500, { 'content-type': 'text/plain; charset=utf-8' });
    res.end('server error: ' + e);
  }
}).listen(port, () => {
  console.log(`[preview] serving out/ at http://localhost:${port}`);
});