import React from 'react';
import { Compass, Footprints, Home, Map as MapIcon } from 'lucide-react';
import { TabKey } from '../types/focustrail';

interface BottomNavProps {
  activeTab: TabKey;
  onSelect: (tab: TabKey) => void;
  floating?: boolean;
}

const ITEMS: { key: TabKey; label: string; Icon: React.FC<{ className?: string }> }[] = [
  { key: 'home', label: '旅程', Icon: Compass },
  { key: 'explore', label: '探索', Icon: MapIcon },
  { key: 'archive', label: '足迹', Icon: Footprints },
  { key: 'cabin', label: '基地', Icon: Home },
];

export const BottomNav: React.FC<BottomNavProps> = ({ activeTab, onSelect, floating }) => {
  const isCabin = activeTab === 'cabin';
  return (
    <nav
      aria-label="主导航"
      className={`fixed bottom-0 left-1/2 -translate-x-1/2 w-full max-w-[430px] z-40 border-t border-[var(--hairline)] ${
        isCabin
          ? 'bg-[var(--bg-surface)]'
          : floating
          ? 'bg-[var(--bg-surface)]/85 backdrop-blur-xl'
          : 'bg-[var(--bg-surface)]/95 backdrop-blur-md'
      }`}
      style={{ paddingBottom: 'env(safe-area-inset-bottom, 0px)' }}
    >
      <div className="grid grid-cols-4 items-center h-16 px-3">
        {ITEMS.map(({ key, label, Icon }) => {
          const isActive = activeTab === key;
          return (
            <button
              key={key}
              type="button"
              onClick={() => onSelect(key)}
              aria-current={isActive ? 'page' : undefined}
              className="flex flex-col items-center justify-center min-h-[44px] min-w-[44px] group focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[var(--ink-primary)] rounded-xl transition-transform active:scale-95"
            >
              <div
                className={`flex items-center justify-center w-9 h-8 rounded-xl transition-colors duration-200 ${
                  isActive
                    ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                    : 'text-[var(--ink-muted)] group-hover:text-[var(--ink-primary)]'
                }`}
              >
                <Icon className="w-[18px] h-[18px]" />
              </div>
              <span
                className={`text-[10px] mt-1 tracking-tight whitespace-nowrap transition-colors ${
                  isActive
                    ? 'font-semibold text-[var(--ink-primary)]'
                    : 'font-medium text-[var(--ink-muted)]'
                }`}
              >
                {label}
              </span>
            </button>
          );
        })}
      </div>
    </nav>
  );
};
