'use client';

import { useState } from 'react';
import { Ico } from '@/lib/icons';
import RouteMiniMap, { type MiniFocus } from './RouteMiniMap';
import type { Landmark } from '@/lib/types';

export type DetailMilestone = {
  name: string;
  km: number;
  note?: string;
  isFinish?: boolean;
  lat: number;
  lng: number;
};

export default function RouteInteractive({
  routeId,
  landmarks,
  milestones,
}: {
  routeId: string;
  landmarks: Landmark[];
  milestones: DetailMilestone[];
}) {
  const [focus, setFocus] = useState<MiniFocus | null>(null);

  function pick(m: DetailMilestone) {
    setFocus({ lat: m.lat, lng: m.lng, nonce: Date.now() });
    const el = document.getElementById('route-trackmap');
    if (el) el.scrollIntoView({ behavior: 'smooth', block: 'center' });
  }

  return (
    <>
      <div className="sectlabel">
        <Ico name="mountain" size={15} />
        真实轨迹预览
        <span className="trailing">
          <Ico name="pin" size={11} />
          点节点定位
        </span>
      </div>
      <RouteMiniMap routeId={routeId} landmarks={landmarks} focus={focus} />

      <div className="sectlabel">
        <Ico name="flag" size={15} />
        沿途里程碑 ({milestones.length})
        <span className="trailing">
          <Ico name="pin" size={11} />
          点节点定位
        </span>
      </div>
      <div className="milestone-card">
        {milestones.map((m, index) => {
          const kmLabel = m.km <= 0 ? '起点' : `${m.km.toFixed(1)} km`;
          const badge = m.isFinish ? '终点' : index === 1 ? '下一站' : null;
          return (
            <button
              type="button"
              className="mile"
              key={`${m.name}-${m.km}`}
              onClick={() => pick(m)}
            >
              <span className="km">{kmLabel}</span>
              <span className="mc">
                <b>{m.name}</b>
                <span>
                  {badge && <i className="badge">{badge}</i>}
                  {m.note}
                </span>
              </span>
              <Ico name="pin" size={13} className="mile-go" />
            </button>
          );
        })}
      </div>
    </>
  );
}