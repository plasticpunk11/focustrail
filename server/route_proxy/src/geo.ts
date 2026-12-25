/**
 * Phase 0 最小 Worker 的几何与校验辅助。
 * 全链路坐标口径（见 docs/地图选点.md §6.1）：
 *   - 调 ORS 用 [lon, lat]；
 *   - Worker 归一化响应对客户端统一用 [lat, lng, ele]。
 */

export interface LatLon {
  lat: number;
  lon: number;
}

const R = 6371000;
const rad = (d: number) => (d * Math.PI) / 180;

export function haversineMeters(a: LatLon, b: LatLon): number {
  const dLat = rad(b.lat - a.lat);
  const dLon = rad(b.lon - a.lon);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

/** 直线距离超出上限 */
export const PLAN_MAX_METERS = 80_000;
/** 直线距离低于下限视为同一点/过近 */
export const PLAN_MIN_METERS = 500;

export function isValidPoint(p: unknown): p is LatLon {
  const q = p as LatLon;
  return (
    q != null &&
    typeof q.lat === 'number' &&
    Number.isFinite(q.lat) &&
    q.lat >= -90 &&
    q.lat <= 90 &&
    typeof q.lon === 'number' &&
    Number.isFinite(q.lon) &&
    q.lon >= -180 &&
    q.lon <= 180
  );
}
