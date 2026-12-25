/**
 * 上游适配器：HeiGIT ORS（directions）与 HeiGIT Pelias（geocode）。
 * Phase 0 最小实现；供应商适配封装在此，未来切换不改客户端契约（docs/地图选点.md §6.4）。
 *
 * 密钥只从 env 读取，永不进代码与日志。
 */

import { haversineMeters, type LatLon } from './geo.ts';

const ORS_BASE = 'https://api.heigit.org/openrouteservice/v2/directions';
const PELIAS_BASE = 'https://api.heigit.org/pelias/v1';
/** 上游单次请求超时（docs §6.4：约 7 s） */
export const UPSTREAM_TIMEOUT_MS = 7_000;

export type Profile = 'foot-hiking' | 'foot-walking';

/** 上游失败的归一化错误（与 docs §6.5 错误码对齐） */
export class UpstreamError extends Error {
  code: string;
  status: number;
  constructor(code: string, status: number, message?: string) {
    super(message ?? code);
    this.code = code;
    this.status = status;
  }
}

export function mapUpstreamStatus(status: number, body: unknown): string {
  const errText = JSON.stringify(body).slice(0, 500);
  // 先识别业务错误码：ORS 的 2010/2004/2009 会携带 404/400 HTTP 状态，不能被状态分支抢先
  if (errText.includes('2010')) return 'no_walkable_network';
  if (errText.includes('2004')) return 'route_too_long';
  if (errText.includes('2009') || errText.includes('2003')) return 'no_path';
  if (status === 429) return 'rate_limited';
  if (status === 403) return 'quota_exhausted';
  return 'provider_unavailable';
}

async function fetchWithTimeout(url: string | URL, init: RequestInit): Promise<Response> {
  const res = await fetch(url, {
    ...init,
    signal: AbortSignal.timeout(UPSTREAM_TIMEOUT_MS),
  });
  return res;
}

function handleFetchError(e: unknown): never {
  if (e instanceof UpstreamError) throw e;
  const name = (e as Error)?.name ?? '';
  if (name === 'TimeoutError' || name === 'AbortError') throw new UpstreamError('timeout', 504);
  throw new UpstreamError('offline', 502, String((e as Error)?.message ?? e));
}

export interface OrsPlan {
  coordinates: [number, number, number][]; // [lat, lng, ele]
  distanceMeters: number;
  ascentMeters: number;
  descentMeters: number;
  /** 类步道（path/track/footway/steps）里程占比 0–1 */
  trailLikeShare: number;
  /** 城市道路里程占比 0–1 */
  urbanShareValue: number;
  /** waytype 摘要：value → meters */
  waytypeMeters: Record<number, number>;
  steps: { name: string; distanceMeters: number; wayPoints: number[] }[];
  rawDistance: number;
}

/** ORS extra_info waytype 枚举（实测 2026-12-21：0 unknown,1 state road,2 road,3 street,4 path,5 track,6 cycleway,7 footway,8 steps,9 ferry,10 construction） */
const URBAN_WAYTYPES = new Set([1, 2, 3]); // state road / road / street
const TRAIL_LIKE_WAYTYPES = new Set([4, 5, 7, 8]); // path / track / footway / steps

/**
 * 调 ORS directions/geojson。失败抛 UpstreamError。
 * 注意：请求 coordinates 用 [lon, lat]；返回统一转 [lat, lng, ele]。
 */
export async function orsDirections(
  profile: Profile,
  start: LatLon,
  end: LatLon,
  apiKey: string,
): Promise<OrsPlan> {
  const url = `${ORS_BASE}/${profile}/geojson`;
  const body = {
    coordinates: [
      [start.lon, start.lat],
      [end.lon, end.lat],
    ],
    instructions: true,
    elevation: true,
    extra_info: ['waytype', 'surface', 'traildifficulty', 'steepness'],
    options: { avoid_features: ['ferries'] },
  };
  let res: Response;
  try {
    res = await fetchWithTimeout(url, {
      method: 'POST',
      headers: {
        Authorization: apiKey,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
    });
  } catch (e) {
    handleFetchError(e);
  }
  if (!res.ok) {
    const text = await res.text().catch(() => '');
    throw new UpstreamError(mapUpstreamStatus(res.status, text), res.status, text.slice(0, 300));
  }
  const json = (await res.json()) as any;
  const feature = json?.features?.[0];
  if (!feature?.geometry?.coordinates?.length) {
    throw new UpstreamError('no_path', 404);
  }
  // [lon, lat, ele?] → [lat, lng, ele]
  const coordinates: [number, number, number][] = feature.geometry.coordinates.map(
    (c: [number, number, number?]) => [c[1], c[0], typeof c[2] === 'number' ? c[2] : 0],
  );
  const props = feature.properties ?? {};
  const summary = props.summary ?? {};
  // 实测（2026-12-21）：响应 extras key 为 waytype（非文档所写 waytypes）；summary 元素为 {value, distance, amount}
  const waytypeSummary = props.extras?.waytype?.summary ?? [];
  const waytypeMeters: Record<number, number> = {};
  for (const s of waytypeSummary) {
    waytypeMeters[s.value] = (waytypeMeters[s.value] ?? 0) + (s.distance ?? 0);
  }
  const totalMeters = Object.values(waytypeMeters).reduce((a, b) => a + b, 0) || 1;
  const urbanMeters = [...URBAN_WAYTYPES].reduce((a, k) => a + (waytypeMeters[k] ?? 0), 0);
  const trailMeters = [...TRAIL_LIKE_WAYTYPES].reduce((a, k) => a + (waytypeMeters[k] ?? 0), 0);
  const stepsSrc: any[] = props.segments?.[0]?.steps ?? [];
  const steps = stepsSrc
    .filter((s) => s.name && s.name !== '-')
    .map((s) => ({
      name: String(s.name),
      distanceMeters: Math.round(s.distance ?? 0),
      wayPoints: (s.way_points ?? []).map((n: number) => Number(n)),
    }));
  return {
    coordinates,
    distanceMeters: Math.round(summary.distance ?? 0),
    // 实测：ascent/descent 在 properties 顶层，不在 summary 里
    ascentMeters: Math.round(props.ascent ?? 0),
    descentMeters: Math.round(props.descent ?? 0),
    trailLikeShare: trailMeters / totalMeters,
    urbanShareValue: urbanMeters / totalMeters,
    waytypeMeters,
    steps,
    rawDistance: Math.round(summary.distance ?? 0),
  };
}

/** ORS waytype 是否呈城市道路主导特征（Phase 0 阈值，样本校准用） */
export function urbanShare(plan: OrsPlan): number {
  return plan.urbanShareValue;
}

/** 类步道（path/track/footway/steps）占比 */
export function trailLikeShare(plan: OrsPlan): number {
  return plan.trailLikeShare;
}

export interface GeocodeResult {
  placeId: string;
  name: string;
  label: string;
  lat: number;
  lon: number;
  countryCode: string;
  region: string;
  category: string;
}

/** Pelias 正向搜索。Phase 0 用 Authorization 头；若实测要求 query 参数在此切换。 */
export async function peliasSearch(
  text: string,
  lang: string,
  size: number,
  apiKey: string,
): Promise<GeocodeResult[]> {
  const url = new URL(`${PELIAS_BASE}/search`);
  url.searchParams.set('text', text);
  url.searchParams.set('lang', lang);
  url.searchParams.set('size', String(size));
  return peliasCall(url, apiKey);
}

/** Pelias 反向地理编码。 */
export async function peliasReverse(
  point: LatLon,
  lang: string,
  apiKey: string,
): Promise<GeocodeResult | null> {
  const url = new URL(`${PELIAS_BASE}/reverse`);
  url.searchParams.set('point.lat', String(point.lat));
  url.searchParams.set('point.lon', String(point.lon));
  url.searchParams.set('lang', lang);
  const results = await peliasCall(url, apiKey);
  return results[0] ?? null;
}

async function peliasCall(url: URL, apiKey: string): Promise<GeocodeResult[]> {
  let res: Response;
  try {
    res = await fetchWithTimeout(url, { headers: { Authorization: apiKey } });
  } catch (e) {
    handleFetchError(e);
  }
  if (!res.ok) {
    const text = await res.text().catch(() => '');
    throw new UpstreamError(mapUpstreamStatus(res.status, text), res.status, text.slice(0, 300));
  }
  const json = (await res.json()) as any;
  const features: any[] = json?.features ?? [];
  return features.map((f) => {
    const p = f.properties ?? {};
    const [lon, lat] = f.geometry?.coordinates ?? [0, 0];
    return {
      placeId: String(p.gid ?? p.source_id ?? ''),
      name: String(p.name ?? ''),
      label: String(p.label ?? ''),
      lat: Number(lat),
      lon: Number(lon),
      countryCode: String(p.country_code ?? '').toUpperCase(),
      region: String(p.region ?? p.locality ?? ''),
      category: String(p.layer ?? p.category ?? ''),
    };
  });
}

/** 起终点吸附距离（请求点 vs 几何首/尾点，Haversine） */
export function snapMeters(requested: LatLon, coordinates: [number, number, number][]): number {
  if (!coordinates.length) return Number.POSITIVE_INFINITY;
  const head = coordinates[0];
  const tail = coordinates[coordinates.length - 1];
  const dHead = haversineMeters(requested, { lat: head[0], lon: head[1] });
  const dTail = haversineMeters(requested, { lat: tail[0], lon: tail[1] });
  return Math.min(dHead, dTail);
}
