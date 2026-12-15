import routesJson from './data/routes.json';
import landmarksJson from './data/trail_landmarks.json';
import { coverCredits } from './credits';
import { coverSrc, focusSecondsForKm } from './format';
import type { CoverCredit, Landmark, RegionPreset, Route } from './types';

export const routes = routesJson as unknown as Route[];

const routeIndex = new Map(routes.map((r) => [r.id, r]));

export function routeById(id: string): Route | undefined {
  return routeIndex.get(id);
}

export function allRouteIds(): string[] {
  return routes.map((r) => r.id);
}

const landmarksDoc = landmarksJson as unknown as {
  landmarks?: Landmark[];
  regionPresets?: RegionPreset[];
  routeShortPlaceLabels?: Record<string, string>;
};

export const landmarks: Landmark[] = landmarksDoc.landmarks ?? [];
export const regionPresets: RegionPreset[] = landmarksDoc.regionPresets ?? [];
export const shortPlaceLabels: Record<string, string> =
  landmarksDoc.routeShortPlaceLabels ?? {};

export function landmarksFor(routeId: string): Landmark[] {
  return landmarks.filter((l) => l.routeId === routeId);
}

export function creditFor(routeId: string): CoverCredit | undefined {
  return coverCredits[routeId];
}

export function cover(route: Route, size: 480 | 960 = 960): string {
  return coverSrc(route.id, size);
}

export function focusMinutes(route: Route): number {
  return Math.round(focusSecondsForKm(route.distanceKm) / 60);
}

export function routePagePath(id: string): string {
  return `/routes/${id}/`;
}

export function focusPagePath(id: string): string {
  return `/experience/focus/${id}/`;
}

export { focusSecondsForKm };
export type { CoverCredit, Landmark, RegionPreset, Route };