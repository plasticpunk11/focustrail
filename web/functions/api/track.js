// Cloudflare Pages Function —— 轻量自定义事件接收端（P3 归因埋点）。
// 纯记录：把事件写入 Workers Logs（wrangler pages deployment tail 可实时查看），不做持久化存储。
// 路由：POST /api/track
//
// 安全约束（B11c）：
// - 字段/大小白名单：只记录已知事件与受限字段，超长/未知字段直接丢弃；
// - 不记录原始 User-Agent 与自由文本（tag 只记 hasTag 布尔）；
// - CORS 收敛到站点与本地预览源（可用 TRACK_ALLOWED_ORIGINS 覆盖，逗号分隔）。

const MAX_BODY_BYTES = 4096;
const ALLOWED_EVENTS = [
  'download_click',
  'focus_start',
  'focus_complete',
  'share_card',
  'web_share',
];
const ATTRIBUTION_KEYS = [
  'utm_source',
  'utm_medium',
  'utm_campaign',
  'utm_content',
  'utm_term',
  'ref',
  'src',
  'channel',
];
const DEFAULT_ALLOWED_ORIGINS = [
  'https://focustrail-web.pages.dev',
  'http://localhost:3000',
  'http://localhost:4173',
];

function allowedOrigins(env) {
  const raw = env?.TRACK_ALLOWED_ORIGINS;
  if (!raw || typeof raw !== 'string') return DEFAULT_ALLOWED_ORIGINS;
  return raw.split(',').map((s) => s.trim()).filter(Boolean);
}

function corsHeaders(origin, env) {
  if (!origin) return {};
  if (!allowedOrigins(env).includes(origin)) return null;
  return {
    'access-control-allow-origin': origin,
    vary: 'Origin',
  };
}

function safeText(value, max) {
  if (typeof value !== 'string') return undefined;
  // 去掉控制字符并截断，避免日志注入与超长内容。
  const cleaned = value.replace(/[\u0000-\u001f\u007f]/g, '').trim();
  return cleaned ? cleaned.slice(0, max) : undefined;
}

function safeId(value) {
  if (typeof value !== 'string') return undefined;
  return /^[a-zA-Z0-9_-]{1,64}$/.test(value) ? value : undefined;
}

function safeNumber(value) {
  return typeof value === 'number' && Number.isFinite(value) ? value : undefined;
}

function uaClass(ua) {
  if (!ua) return 'unknown';
  if (/micromessenger/i.test(ua)) return 'wechat';
  if (/iphone|ipad|ipod/i.test(ua)) return 'ios';
  if (/android/i.test(ua)) return 'android';
  return 'desktop';
}

function sanitizeReferrer(value) {
  const text = safeText(value, 300);
  if (!text) return undefined;
  try {
    return new URL(text).origin;
  } catch {
    return undefined;
  }
}

function sanitizePayload(raw) {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const event =
    typeof raw.event === 'string' && ALLOWED_EVENTS.includes(raw.event) ? raw.event : null;
  if (!event) return null;

  const out = {
    event,
    ts: safeNumber(raw.ts),
    path: safeText(raw.path, 200),
    referrer: sanitizeReferrer(raw.referrer),
    lang: safeText(raw.lang, 20),
    screen:
      typeof raw.screen === 'string' && /^\d{2,5}x\d{2,5}$/.test(raw.screen)
        ? raw.screen
        : undefined,
  };
  for (const key of ATTRIBUTION_KEYS) {
    const value = safeText(raw[key], 120);
    if (value) out[key] = value;
  }
  const props = {};
  if (typeof raw.wechat === 'boolean') props.wechat = raw.wechat;
  if (typeof raw.hasTag === 'boolean') props.hasTag = raw.hasTag;
  if (typeof raw.justFinished === 'boolean') props.justFinished = raw.justFinished;
  if (typeof raw.abandoned === 'boolean') props.abandoned = raw.abandoned;
  const routeId = safeId(raw.routeId);
  if (routeId) props.routeId = routeId;
  const mode = safeId(raw.mode);
  if (mode) props.mode = mode;
  const effectiveSeconds = safeNumber(raw.effectiveSeconds);
  if (effectiveSeconds !== undefined) {
    props.effectiveSeconds = Math.max(0, Math.round(effectiveSeconds));
  }
  if (Object.keys(props).length > 0) out.props = props;
  return out;
}

export async function onRequestPost({ request, env }) {
  const origin = request.headers.get('origin');
  const cors = corsHeaders(origin, env);
  if (cors === null) {
    return new Response(null, { status: 403, headers: { 'cache-control': 'no-store' } });
  }
  const baseHeaders = { ...cors, 'cache-control': 'no-store' };
  try {
    const declared = Number(request.headers.get('content-length') || 0);
    if (declared > MAX_BODY_BYTES) {
      return new Response(null, { status: 413, headers: baseHeaders });
    }
    const text = await request.text();
    if (typeof text !== 'string' || text.length > MAX_BODY_BYTES) {
      return new Response(null, { status: 413, headers: baseHeaders });
    }
    const payload = sanitizePayload(JSON.parse(text));
    if (!payload) {
      return new Response(null, { status: 400, headers: baseHeaders });
    }
    const enriched = {
      ...payload,
      country: request.cf?.country ?? null,
      colo: request.cf?.colo ?? null,
      uaClass: uaClass(request.headers.get('user-agent') || ''),
    };
    console.log('[track]', JSON.stringify(enriched));
  } catch {
    /* malformed payload: ignore */
  }
  return new Response(null, { status: 204, headers: baseHeaders });
}

export async function onRequestOptions({ request, env }) {
  const origin = request.headers.get('origin');
  const cors = corsHeaders(origin, env);
  if (cors === null) {
    return new Response(null, { status: 403, headers: { 'cache-control': 'no-store' } });
  }
  return new Response(null, {
    status: 204,
    headers: {
      ...cors,
      'access-control-allow-methods': 'POST, OPTIONS',
      'access-control-allow-headers': 'content-type',
      'access-control-max-age': '86400',
      'cache-control': 'no-store',
    },
  });
}

export async function onRequest({ request, env }) {
  if (request.method === 'OPTIONS') return onRequestOptions({ request, env });
  if (request.method === 'POST') return onRequestPost({ request, env });
  return new Response(null, {
    status: 405,
    headers: { allow: 'POST, OPTIONS', 'cache-control': 'no-store' },
  });
}
