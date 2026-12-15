'use client';

import { Ico } from '@/lib/icons';
import DownloadButton from '@/components/DownloadButton';

export default function AppShell({
  title,
  backHref = '/app/explore/',
  backLabel = '返回探索',
  right,
  children,
}: {
  title: string;
  backHref?: string;
  backLabel?: string;
  right?: React.ReactNode;
  children: React.ReactNode;
}) {
  return (
    <div className="app-shell">
      <header className="app-bar">
        <a className="app-bar-btn" href={backHref} aria-label={backLabel}>
          <Ico name="back" size={18} />
        </a>
        <div className="app-bar-title">{title}</div>
        <div className="app-bar-right">
          {right}
          <DownloadButton className="app-bar-btn" />
        </div>
      </header>
      <main className="app-main">{children}</main>
    </div>
  );
}