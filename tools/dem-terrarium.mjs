/**
 * Mapzen Terrarium DEM 采样（AWS elevation-tiles-prod，免费、全球 30m 级）。
 * - 瓦片缓存到 tools/.cache/dem-terrarium/<z>/<x>/<y>.png
 * - 双线性插值；ele 取整米
 * - 累计爬升：3 点平滑 + 5m 迟滞，仅累加正向增量
 * 用法：import { sampleTrackEle, gainHysteresis } from './dem-terrarium.mjs'
 */
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';

const ROOT = process.cwd();
const CACHE = path.join(ROOT, 'tools/.cache/dem-terrarium');
const TILE_URL = (z, x, y) => `https://s3.amazonaws.com/elevation-tiles-prod/terrarium/${z}/${x}/${y}.png`;

const tileMem = new Map();

function paeth(a, b, c) {
  const p = a + b - c;
  const pa = Math.abs(p - a);
  const pb = Math.abs(p - b);
  const pc = Math.abs(p - c);
  if (pa <= pb && pa <= pc) return a;
  return pb <= pc ? b : c;
}

function decodePng(buf) {
  if (buf.readUInt32BE(0) !== 0x89504e47) throw new Error('not png');
  let pos = 8;
  let w = 0;
  let h = 0;
  let bitDepth = 0;
  let colorType = 0;
  const idat = [];
  while (pos < buf.length) {
    const len = buf.readUInt32BE(pos);
    const type = buf.toString('ascii', pos + 4, pos + 8);
    const data = buf.slice(pos + 8, pos + 8 + len);
    if (type === 'IHDR') {
      w = data.readUInt32BE(0);
      h = data.readUInt32BE(4);
      bitDepth = data[8];
      colorType = data[9];
    } else if (type === 'IDAT') idat.push(data);
    else if (type === 'IEND') break;
    pos += 12 + len;
  }
  if (bitDepth !== 8) throw new Error('unsupported bit depth ' + bitDepth);
  const bpp = colorType === 6 ? 4 : colorType === 2 ? 3 : 0;
  if (!bpp) throw new Error('unsupported color type ' + colorType);
  const raw = zlib.inflateSync(Buffer.concat(idat));
  const stride = w * bpp;
  const out = Buffer.alloc(stride * h);
  let prev = Buffer.alloc(stride);
  for (let y = 0; y < h; y++) {
    const filter = raw[y * (stride + 1)];
    const row = raw.slice(y * (stride + 1) + 1, (y + 1) * (stride + 1));
    const cur = out.slice(y * stride, (y + 1) * stride);
    for (let i = 0; i < stride; i++) {
      const a = i >= bpp ? cur[i - bpp] : 0;
      const b = prev[i];
      const c = i >= bpp ? prev[i - bpp] : 0;
      let v = row[i];
      if (filter === 1) v += a;
      else if (filter === 2) v += b;
      else if (filter === 3) v += (a + b) >> 1;
      else if (filter === 4) v += paeth(a, b, c);
      cur[i] = v & 0xff;
    }
    prev = cur;
  }
  return { w, h, bpp, data: out };
}

async function getTile(z, x, y) {
  const key = `${z}/${x}/${y}`;
  if (tileMem.has(key)) return tileMem.get(key);
  const file = path.join(CACHE, String(z), String(x), `${y}.png`);
  let buf;
  if (fs.existsSync(file)) buf = fs.readFileSync(file);
  else {
    const res = await fetch(TILE_URL(z, x, y), { headers: { 'user-agent': 'focustrail-dem/1.0' }, signal: AbortSignal.timeout(45000) });
    if (!res.ok) throw new Error(`terrarium ${z}/${x}/${y} HTTP ${res.status}`);
    buf = Buffer.from(await res.arrayBuffer());
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, buf);
    await new Promise((r) => setTimeout(r, 120));
  }
  const png = decodePng(buf);
  tileMem.set(key, png);
  return png;
}

function pixelEle(png, px, py) {
  const i = (py * png.w + px) * png.bpp;
  const R = png.data[i];
  const G = png.data[i + 1];
  const B = png.data[i + 2];
  return R * 256 + G + B / 256 - 32768;
}

/** 双线性采样：lat/lng → 海拔（米） */
export async function sampleEle(lat, lng, z = 13) {
  const n = 2 ** z;
  const gx = ((lng + 180) / 360) * 256 * n;
  const latRad = (lat * Math.PI) / 180;
  const gy = ((1 - Math.log(Math.tan(latRad) + 1 / Math.cos(latRad)) / Math.PI) / 2) * 256 * n;
  const fx = gx - 0.5;
  const fy = gy - 0.5;
  const x0 = Math.floor(fx);
  const y0 = Math.floor(fy);
  const tx = fx - x0;
  const ty = fy - y0;
  const vals = [];
  for (const [dx, dy] of [[0, 0], [1, 0], [0, 1], [1, 1]]) {
    const px = x0 + dx;
    const py = y0 + dy;
    const tileX = Math.floor(px / 256);
    const tileY = Math.floor(py / 256);
    const png = await getTile(z, tileX, tileY);
    vals.push(pixelEle(png, ((px % 256) + 256) % 256, ((py % 256) + 256) % 256));
  }
  const top = vals[0] * (1 - tx) + vals[1] * tx;
  const bot = vals[2] * (1 - tx) + vals[3] * tx;
  return Math.round(top * (1 - ty) + bot * ty);
}

/** 沿轨迹逐点采样高程，返回带 ele 的点数组 */
export async function sampleTrackEle(points, z = 13) {
  const out = [];
  for (const p of points) {
    out.push({ lat: p.lat, lng: p.lng, ele: await sampleEle(p.lat, p.lng, z) });
  }
  return out;
}

/** 3 点平滑 + 5m 迟滞累计爬升 */
export function gainHysteresis(points, threshold = 5) {
  const ele = points.map((p) => p.ele ?? 0);
  const sm = ele.map((_, i) => {
    const a = ele[Math.max(0, i - 1)];
    const b = ele[i];
    const c = ele[Math.min(ele.length - 1, i + 1)];
    return (a + b + c) / 3;
  });
  let gain = 0;
  let ref = sm[0] ?? 0;
  for (let i = 1; i < sm.length; i++) {
    const d = sm[i] - ref;
    if (d >= threshold) {
      gain += d;
      ref = sm[i];
    } else if (d <= -threshold) {
      ref = sm[i];
    }
  }
  return Math.round(gain);
}
