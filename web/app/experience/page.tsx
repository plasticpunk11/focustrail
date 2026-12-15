import FocusMap from '@/components/FocusMap';
import routesData from '@/lib/data/routes.json';
import landmarksData from '@/lib/data/trail_landmarks.json';

type Coord = { lat: number; lng: number; ele?: number };
type Milestone = { name: string; km: number };
type Route = {
  id: string;
  name: string;
  region?: string;
  distanceKm: number;
  coordinates: Coord[];
  milestones?: Milestone[];
};
type Landmark = {
  routeId: string;
  name: string;
  kind?: string;
  lat: number;
  lng: number;
  eleM?: number;
};

export default function ExperiencePage() {
  const routes = routesData as unknown as Route[];
  const route =
    routes.find((r) => r.id === 'wugongshan-classic') || routes[0];

  const allLandmarks =
    (landmarksData as unknown as { landmarks?: Landmark[] }).landmarks || [];
  const landmarks = allLandmarks.filter((l) => l.routeId === route.id);

  const focusRoute = {
    id: route.id,
    name: route.name,
    region: route.region || '',
    distanceKm: route.distanceKm,
    coords: route.coordinates.map((c) => [c.lng, c.lat] as [number, number]),
    milestones: route.milestones || [],
    landmarks: landmarks.map((l) => ({
      name: l.name,
      kind: l.kind,
      lat: l.lat,
      lng: l.lng,
      eleM: l.eleM,
    })),
  };

  return <FocusMap route={focusRoute} />;
}