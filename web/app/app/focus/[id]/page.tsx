import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import FocusFlow, { type FocusMeta } from '@/components/focus/FocusFlow';
import { allRouteIds, landmarksFor, routeById } from '@/lib/catalog';
import { buildTerrainPresets } from '@/lib/terrain';

type Params = { id: string };

export function generateStaticParams(): Params[] {
  return allRouteIds().map((id) => ({ id }));
}

export const metadata: Metadata = {
  title: '专注',
  robots: { index: false, follow: false },
};

export default async function AppFocusPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const route = routeById(id);
  if (!route) notFound();

  const landmarks = landmarksFor(id);
  const presets = buildTerrainPresets(route, landmarks);
  const meta: FocusMeta = {
    id: route.id,
    name: route.name,
    region: route.region,
    distanceKm: route.distanceKm,
    milestones: route.milestones.map((m) => ({
      name: m.name,
      km: m.km,
      note: m.note,
      isFinish: m.isFinish,
    })),
    landmarks,
    presets,
  };

  return <FocusFlow meta={meta} />;
}