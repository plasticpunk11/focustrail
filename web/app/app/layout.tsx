import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: { default: 'FocusTrail', template: '%s · FocusTrail' },
  robots: { index: false, follow: false },
};

export default function AppLayout({ children }: { children: React.ReactNode }) {
  return <div className="app-root">{children}</div>;
}