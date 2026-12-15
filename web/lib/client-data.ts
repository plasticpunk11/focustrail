import type { MapMeta, MapRoute } from './types';

let routesPromise: Promise<MapRoute[]> | null = null;
let metaPromise: Promise<MapMeta> | null = null;

export function loadMapRoutes(): Promise<MapRoute[]> {
  if (!routesPromise) {
    routesPromise = fetch('/data/routes-map.json')
      .then((r) => {
        if (!r.ok) throw new Error(`routes-map ${r.status}`);
        return r.json();
      })
      .catch((error) => {
        routesPromise = null;
        throw error;
      });
  }
  return routesPromise;
}

export function loadMapMeta(): Promise<MapMeta> {
  if (!metaPromise) {
    metaPromise = fetch('/data/map-meta.json')
      .then((r) => {
        if (!r.ok) throw new Error(`map-meta ${r.status}`);
        return r.json();
      })
      .catch((error) => {
        metaPromise = null;
        throw error;
      });
  }
  return metaPromise;
}

export type RegionFilter = 'all' | 'china' | 'intl';
export type DifficultyFilter = 'all' | 'easy' | 'mid' | 'hard';

export function routeMatches(
  route: MapRoute,
  query: string,
  region: RegionFilter,
  difficulty: DifficultyFilter,
): boolean {
  const q = query.trim().toLowerCase();
  if (q) {
    const hay =
      `${route.name} ${route.englishName} ${route.region} ${route.themes.join(' ')}`.toLowerCase();
    if (!hay.includes(q)) return false;
  }
  if (region === 'china' && route.country !== '中国') return false;
  if (region === 'intl' && route.country === '中国') return false;
  if (difficulty === 'easy' && route.difficulty > 2) return false;
  if (difficulty === 'mid' && route.difficulty !== 3) return false;
  if (difficulty === 'hard' && route.difficulty < 4) return false;
  return true;
}

export function activeFilterCount(region: RegionFilter, difficulty: DifficultyFilter): number {
  return (region === 'all' ? 0 : 1) + (difficulty === 'all' ? 0 : 1);
}

const COMPLETED_KEY = 'ft.completedRoutes.v1';

export function readCompletedRoutes(): string[] {
  if (typeof window === 'undefined') return [];
  try {
    const raw = window.localStorage.getItem(COMPLETED_KEY);
    const parsed = raw ? JSON.parse(raw) : [];
    return Array.isArray(parsed) ? parsed.filter((x) => typeof x === 'string') : [];
  } catch {
    return [];
  }
}

export function markRouteCompleted(routeId: string): void {
  if (typeof window === 'undefined') return;
  try {
    const current = new Set(readCompletedRoutes());
    current.add(routeId);
    window.localStorage.setItem(COMPLETED_KEY, JSON.stringify([...current]));
  } catch {
    /* storage unavailable */
  }
}

export function clearRouteCompleted(routeId: string): void {
  if (typeof window === 'undefined') return;
  try {
    const next = readCompletedRoutes().filter((id) => id !== routeId);
    window.localStorage.setItem(COMPLETED_KEY, JSON.stringify(next));
  } catch {
    /* storage unavailable */
  }
}