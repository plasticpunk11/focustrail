'use client';

import { useEffect } from 'react';

export default function LegacyExploreRedirect() {
  useEffect(() => {
    window.location.replace('/app/explore/');
  }, []);
  return (
    <div className="map-state" style={{ position: 'fixed' }}>
      <div className="spinner" />
      <div className="big">正在进入 Web 版…</div>
    </div>
  );
}