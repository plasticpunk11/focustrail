/**
 * route_proxy · Phase 0 最小 Worker
 *
 * 接口契约见 docs/地图选点.md §6：
 *   POST /v1/plan            A→B 路线规划（自动 profile，最多 2 次上游调用）
 *   GET  /v1/geocode         地名搜索
 *   GET  /v1/reverse-geocode 反向地理编码
 *
 * Phase 0 范围：校验、自动 profile、错误归一化、超时；B10b 起加 CORS 白名单与限流。
 * 日志只记 requestId、耗时、状态、距离分桶、错误码、profile；不记原始坐标与用户标识。
 */

import { corsHeaders, parseAllowedOrigins } from './cors.ts';
import { PLAN_MAX_METERS, PLAN_MIN_METERS, haversineMeters, isValidPoint, type LatLon } from './geo.ts';
import {
  UpstreamError,
  orsDirections,
  peliasReverse,
  peliasSearch,
  snapMeters,
  trailLikeShare,
  urbanShare,
  type Profile,
} from './providers.ts';
import { FixedWindowRateLimiter } from './rate_limit.ts';

export interface Env {
  ORS_API_KEY?: string;
  FEATURE_ENABLED?: string;
  /** 逗号分隔的 CORS 白名单；未配置时用默认上线域名 + 本地开发预览。 */
  ALLOWED_ORIGINS?: string;
  /** 单 IP 每分钟请求上限（默认 30）。 */
  RATE_LIMIT_PER_MINUTE?: string;
}

interface Responder {
  json(data: unknown, status?: number, extraHeaders?: Record<string, string>): Response;
  fail(code: string, status: number, message?: string): Response;
}

function makeResponder(cors: Record<string, string>): Responder {
  const json = (data: unknown, status = 200, extraHeaders: Record<string, string> = {}): Response =>
    new Response(JSON.stringify(data), {
      status,
      headers: { 'Content-Type': 'application/json', ...cors, ...extraHeaders },
    });
  return {
    json,
    fail: (code: string, status: number, message?: string): Response =>
      json({ error: { code, message: message ?? code } }, status),
  };
}

function newRequestId(): string {
  return `req_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 8)}`;
}

/** 距离分桶（日志脱敏：只记数量级不记坐标） */
function distanceBucket(meters: number): string {
  if (meters < 1000) return '<1km';
  if (meters < 5000) return '1-5km';
  if (meters < 20000) return '5-20km';
  if (meters < 80000) return '20-80km';
  return '>80km';
}

export interface PlanRequest {
  start: LatLon;
  end: LatLon;
  locale?: string;
}

export function parsePlanRequest(raw: string | null): PlanRequest | null {
  if (!raw || raw.length > 8192) return null;
  try {
    const body = JSON.parse(raw) as any;
    if (!isValidPoint(body?.start) || !isValidPoint(body?.end)) return null;
    return {
      start: { lat: body.start.lat, lon: body.start.lon },
      end: { lat: body.end.lat, lon: body.end.lon },
      locale: typeof body.locale === 'string' ? body.locale.slice(0, 12) : undefined,
    };
  } catch {
    return null;
  }
}

/** 自动 profile 策略（docs §4.2）：首选 hiking；城市特征或失败时切 walking；最多 2 次上游 */
async function planAutoProfile(req: PlanRequest, apiKey: string, respond: Responder): Promise<Response> {
  const straight = haversineMeters(req.start, req.end);
  if (straight < PLAN_MIN_METERS) {
    return respond.fail('same_point', 422);
  }
  if (straight > PLAN_MAX_METERS) {
    return respond.fail('route_too_long', 422);
  }

  const started = Date.now();
  let selected: Profile = 'foot-hiking';
  let plan: Awaited<ReturnType<typeof orsDirections>> | null = null;
  let attempts = 0;
  let firstError: UpstreamError | null = null;

  try {
    plan = await orsDirections('foot-hiking', req.start, req.end, apiKey);
    attempts++;
  } catch (e) {
    firstError = e instanceof UpstreamError ? e : new UpstreamError('provider_unavailable', 502);
    attempts++;
  }

  const URBAN_SHARE_THRESHOLD = 0.5; // Phase 0 样本校准（实测：东京城市步行 urban 1.6%，黄山路 100%）
  const MIN_TRAIL_LIKE_SHARE = 0.1; // 类步道（path/track/footway/steps）占比下限

  const hikingLooksUrban =
    plan != null && (urbanShare(plan) >= URBAN_SHARE_THRESHOLD || trailLikeShare(plan) < MIN_TRAIL_LIKE_SHARE);

  if (plan == null || hikingLooksUrban) {
    let walkingPlan: Awaited<ReturnType<typeof orsDirections>> | null = null;
    try {
      walkingPlan = await orsDirections('foot-walking', req.start, req.end, apiKey);
      attempts++;
    } catch (e) {
      // 第二次失败：若 hiking 也失败，返回更有信息量的错误；若 hiking 成功则继续用 hiking
      if (plan == null) {
        const second = e instanceof UpstreamError ? e : new UpstreamError('provider_unavailable', 502);
        const code = preferInformative(firstError?.code, second.code);
        console.log(
          JSON.stringify({
            requestId: newRequestId(),
            op: 'plan',
            attempts,
            bucket: distanceBucket(straight),
            profile: 'none',
            code,
            ms: Date.now() - started,
          }),
        );
        return respond.fail(code, 502);
      }
    }
    if (walkingPlan != null) {
      selected = 'foot-walking';
      plan = walkingPlan;
    }
  }

  if (plan == null) {
    // 理论不可达：plan 为空且未提前 return
    return respond.fail('provider_unavailable', 502);
  }

  const snapStart = snapMeters(req.start, plan.coordinates);
  const snapEnd = snapMeters(req.end, plan.coordinates);
  const warnings: { code: string; value?: number }[] = [];
  if (snapStart > 150 || snapEnd > 150) {
    warnings.push({ code: 'snap_far', value: Math.round(Math.max(snapStart, snapEnd)) });
  }
  const urbanShareValue = urbanShare(plan);
  if (urbanShareValue >= URBAN_SHARE_THRESHOLD) {
    warnings.push({ code: 'road_share_high', value: +urbanShareValue.toFixed(2) });
  }

  console.log(
    JSON.stringify({
      requestId: newRequestId(),
      op: 'plan',
      attempts,
      bucket: distanceBucket(plan.distanceMeters),
      profile: selected,
      code: 'ok',
      ms: Date.now() - started,
    }),
  );

  return respond.json({
    plan_id: `plan_${Math.random().toString(36).slice(2, 10)}`,
    selected_profile: selected,
    distance_meters: plan.distanceMeters,
    ascent_meters: plan.ascentMeters,
    descent_meters: plan.descentMeters,
    geometry: {
      type: 'LineString',
      coordinates: plan.coordinates, // [lat, lng, ele]
    },
    start: { ...req.start, snap_meters: Math.round(snapStart) },
    end: { ...req.end, snap_meters: Math.round(snapEnd) },
    steps: plan.steps,
    warnings,
    attribution: 'openrouteservice · OpenStreetMap contributors',
  });
}

export function preferInformative(a?: string, b?: string): string {
  // docs §4.2：两次失败时优先 no_walkable_network / no_path
  const priority = ['no_walkable_network', 'no_path', 'route_too_long', 'rate_limited', 'quota_exhausted', 'timeout', 'offline', 'provider_unavailable'];
  for (const c of priority) {
    if (a === c) return c;
    if (b === c) return c;
  }
  return a ?? b ?? 'provider_unavailable';
}

export function langOf(locale: string | null): string {
  const l = (locale ?? 'zh').toLowerCase();
  if (l.startsWith('ja')) return 'ja';
  if (l.startsWith('zh')) return 'zh';
  if (l.startsWith('en')) return 'en';
  return l || 'zh';
}

export function parseRateLimit(raw: string | undefined): number {
  const parsed = Number(raw);
  if (!Number.isFinite(parsed) || parsed < 1) return 30;
  return Math.min(600, Math.floor(parsed));
}

const limiters = new Map<number, FixedWindowRateLimiter>();

function limiterFor(limitPerMinute: number): FixedWindowRateLimiter {
  let limiter = limiters.get(limitPerMinute);
  if (!limiter) {
    limiter = new FixedWindowRateLimiter(limitPerMinute);
    limiters.set(limitPerMinute, limiter);
  }
  return limiter;
}

async function handleGeocode(url: URL, apiKey: string, respond: Responder): Promise<Response> {
  const q = url.searchParams.get('q');
  const lat = Number(url.searchParams.get('focus.lat'));
  const lon = Number(url.searchParams.get('focus.lon'));
  const lang = langOf(url.searchParams.get('lang'));
  const limit = Math.min(8, Math.max(1, Number(url.searchParams.get('limit') ?? 6)));
  if (!q || q.trim().length < 1) return respond.fail('invalid_request', 400);
  const text = q.trim().slice(0, 120);
  const results = await peliasSearch(text, lang, limit, apiKey);
  return respond.json({ results });
}

async function handleReverseGeocode(url: URL, apiKey: string, respond: Responder): Promise<Response> {
  const lat = Number(url.searchParams.get('lat'));
  const lon = Number(url.searchParams.get('lon'));
  if (!Number.isFinite(lat) || !Number.isFinite(lon) || Math.abs(lat) > 90 || Math.abs(lon) > 180) {
    return respond.fail('invalid_request', 400);
  }
  const lang = langOf(url.searchParams.get('lang'));
  const result = await peliasReverse({ lat, lon }, lang, apiKey);
  return respond.json({ result });
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const origin = request.headers.get('Origin');
    const allowedOrigins = parseAllowedOrigins(env.ALLOWED_ORIGINS);
    const cors = corsHeaders(origin, allowedOrigins);
    const respond = makeResponder(cors);

    if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });

    if (url.pathname === '/health') {
      return respond.json({ ok: true, featureEnabled: env.FEATURE_ENABLED !== 'false' });
    }
    if (env.FEATURE_ENABLED === 'false') {
      return respond.fail('feature_disabled', 503);
    }

    const rateKey = request.headers.get('CF-Connecting-IP') ?? 'unknown';
    const decision = limiterFor(parseRateLimit(env.RATE_LIMIT_PER_MINUTE)).check(rateKey);
    if (!decision.allowed) {
      return respond.fail('rate_limited', 429, undefined);
    }

    const apiKey = env.ORS_API_KEY;
    if (!apiKey) {
      return respond.fail('provider_unavailable', 503, 'server key missing');
    }

    try {
      if (url.pathname === '/v1/plan' && request.method === 'POST') {
        const req = parsePlanRequest(await request.text());
        if (!req) return respond.fail('invalid_request', 400);
        return await planAutoProfile(req, apiKey, respond);
      }
      if (url.pathname === '/v1/geocode' && request.method === 'GET') {
        return await handleGeocode(url, apiKey, respond);
      }
      if (url.pathname === '/v1/reverse-geocode' && request.method === 'GET') {
        return await handleReverseGeocode(url, apiKey, respond);
      }
      return respond.fail('not_found', 404);
    } catch (e) {
      if (e instanceof UpstreamError) {
        return respond.fail(e.code, e.status >= 400 ? e.status : 502);
      }
      console.log(JSON.stringify({ op: 'error', message: String((e as Error)?.message ?? e).slice(0, 200) }));
      return respond.fail('provider_unavailable', 500);
    }
  },
};
