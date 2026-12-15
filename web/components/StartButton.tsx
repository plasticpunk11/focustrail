'use client';

import { useState } from 'react';
import { Ico } from '@/lib/icons';

export default function StartButton({ label = '从这里出发' }: { label?: string }) {
  const [toast, setToast] = useState(false);
  return (
    <>
      <button
        className="btn btn-primary"
        type="button"
        onClick={() => {
          setToast(true);
          window.setTimeout(() => setToast(false), 2800);
        }}
      >
        {label}
        <Ico name="arrowRight" size={16} />
      </button>
      {toast && (
        <div className="app-toast">专注体验将在 P2 交付，当前可先浏览路线与轨迹</div>
      )}
    </>
  );
}