import type { Metadata } from 'next';
import ExploreShell from '@/components/ExploreShell';

export const metadata: Metadata = {
  title: '探索',
  robots: { index: false, follow: false },
};

export default function AppExplorePage() {
  return <ExploreShell />;
}