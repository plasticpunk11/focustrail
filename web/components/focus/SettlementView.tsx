'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import AppShell from '@/components/AppShell';
import { Ico } from '@/lib/icons';
import { formatDistance, formatKm, formatTimer } from '@/lib/format';
import { track } from '@/lib/analytics';
import {
  clearResult,
  loadResult,
  streakDays,
  todayMinutes,
  type FocusResult,
} from '@/lib/focus-store';

function drawPoster(r: FocusResult): string {
  const W = 1080;
  const H = 1440;
  const canvas = document.createElement('canvas');
  canvas.width = W;
  canvas.height = H;
  const ctx = canvas.getContext('2d');
  if (!ctx) return '';
  const font = '"PingFang SC", "Microsoft YaHei", system-ui, sans-serif';
  const mono = '"JetBrains Mono", monospace';

  ctx.fillStyle = '#f4f4f2';
  ctx.fillRect(0, 0, W, H);

  ctx.fillStyle = '#0b0b0c';
  ctx.beginPath();
  ctx.roundRect(80, 80, 64, 64, 18);
  ctx.fill();
  ctx.fillStyle = '#fff';
  ctx.font = `700 30px ${font}`;
  ctx.fillText('F', 104, 124);

  ctx.fillStyle = '#0b0b0c';
  ctx.font = `700 42px ${font}`;
  ctx.fillText('FocusTrail', 164, 126);

  ctx.fillStyle = '#9c9c9f';
  ctx.font = `500 26px ${mono}`;
  ctx.fillText(r.region.toUpperCase(), 80, 300);

  ctx.fillStyle = '#0b0b0c';
  ctx.font = `800 88px ${font}`;
  ctx.fillText(r.routeName, 80, 410);

  const pct = r.distanceKm > 0 ? (r.newWalkedMeters / (r.distanceKm * 1000)) * 100 : 0;

  ctx.fillStyle = '#e6e6e2';
  ctx.beginPath();
  ctx.roundRect(80, 500, 920, 22, 11);
  ctx.fill();
  ctx.fillStyle = '#0b0b0c';
  ctx.beginPath();
  ctx.roundRect(80, 500, Math.max(22, (920 * Math.min(100, pct)) / 100), 22, 11);
  ctx.fill();
  ctx.fillStyle = '#58585c';
  ctx.font = `600 28px ${mono}`;
  ctx.fillText(`累计进度 ${pct.toFixed(1)}%`, 80, 574);

  const rows: [string, string][] = [
    ['本次行进', `+${formatDistance(r.sessionMeters)}`],
    ['有效专注', formatTimer(r.effectiveSeconds)],
    ['已走 / 全程', `${formatKm(r.newWalkedMeters / 1000)} / ${formatKm(r.distanceKm)} km`],
    ['专注事务', r.tagName],
  ];
  let y = 700;
  for (const [label, value] of rows) {
    ctx.fillStyle = '#9c9c9f';
    ctx.font = `500 30px ${font}`;
    ctx.fillText(label, 80, y);
    ctx.fillStyle = '#0b0b0c';
    ctx.font = `700 44px ${mono}`;
    ctx.textAlign = 'right';
    ctx.fillText(value, 1000, y);
    ctx.textAlign = 'left';
    ctx.strokeStyle = '#e2e2dd';
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(80, y + 34);
    ctx.lineTo(1000, y + 34);
    ctx.stroke();
    y += 130;
  }

  if (r.justFinished) {
    ctx.fillStyle = '#0b0b0c';
    ctx.font = `700 34px ${font}`;
    ctx.fillText('抵达路线终点 · 完整走完', 80, 1250);
  }

  ctx.fillStyle = '#9c9c9f';
  ctx.font = `500 24px ${font}`;
  const date = new Date(r.endedAtMs).toLocaleDateString('zh-CN');
  ctx.fillText(`真实山脊 · 专注里程 · ${date}`, 80, 1350);

  return canvas.toDataURL('image/png');
}

export default function SettlementView() {
  const router = useRouter();
  const [ready, setReady] = useState(false);
  const [result, setResult] = useState<FocusResult | null>(null);
  const [poster, setPoster] = useState('');

  useEffect(() => {
    setResult(loadResult());
    setReady(true);
  }, []);

  async function sharePoster(dataUrl: string, routeId: string) {
    try {
      const blob = await (await fetch(dataUrl)).blob();
      const file = new File([blob], `focustrail-${routeId}.png`, { type: 'image/png' });
      const nav = navigator as Navigator & { canShare?: (data: ShareData) => boolean };
      if (nav.share && nav.canShare && nav.canShare({ files: [file] })) {
        await nav.share({
          files: [file],
          title: 'FocusTrail 成绩卡',
          text: '我在 FocusTrail 走完了一段真实山脊',
        });
        track('web_share', { routeId });
      } else {
        const a = document.createElement('a');
        a.href = dataUrl;
        a.download = `focustrail-${routeId}.png`;
        a.click();
      }
    } catch {
      /* 用户取消分享或不支持时静默 */
    }
  }

  if (!ready) return null;

  if (!result) {
    return (
      <AppShell title="结算" backHref="/app/explore/">
        <div className="settle-empty">
          <Ico name="compass" size={30} />
          <b>还没有可结算的专注</b>
          <span>先挑一段路线，走完一程再来看看。</span>
          <button type="button" className="btn btn-primary btn-sm" onClick={() => router.push('/app/explore/')}>
            去探索路线
          </button>
        </div>
      </AppShell>
    );
  }

  const distance = result.distanceKm * 1000;
  const pct = distance > 0 ? (result.newWalkedMeters / distance) * 100 : 0;
  const today = todayMinutes();
  const streak = streakDays();

  return (
    <AppShell title="结算" backHref="/app/explore/">
      <div className="settle">
        <div className="settle-head">
          <div className="settle-eyebrow">
            {result.justFinished ? '抵达路线终点' : '今日扎营休息'} · {result.tagName}
          </div>
          <h1>{result.routeName}</h1>
          <div className="settle-sub">{result.region}</div>
        </div>

        <div className="settle-stats">
          <div className="settle-big">
            <b>{formatTimer(result.effectiveSeconds)}</b>
            <span>有效专注</span>
          </div>
          <div className="settle-big">
            <b>+{formatDistance(result.sessionMeters)}</b>
            <span>本次行进</span>
          </div>
        </div>

        <div className="settle-progress">
          <div className="settle-progress-row">
            <span>累计进度</span>
            <b>{pct.toFixed(1)}%</b>
          </div>
          <div className="settle-bar">
            <i style={{ width: `${Math.min(100, pct)}%` }} />
          </div>
          <div className="settle-progress-row muted">
            <span>已走 {formatKm(result.newWalkedMeters / 1000)} km</span>
            <span>全程 {formatKm(result.distanceKm)} km</span>
          </div>
          <p className="settle-note">
            {result.justFinished
              ? '这条路已被你完整走完，进度保存在终点。'
              : '断点已保存，下次从当前位置继续。'}
          </p>
          {result.overflowMeters > 0.5 && (
            <p className="settle-overflow">
              超出终点的 {formatDistance(result.overflowMeters)} 已计入你的累计总里程
            </p>
          )}
        </div>

        {result.milestonesHit.length > 0 && (
          <div className="settle-section">
            <div className="settle-section-title">解锁新里程碑</div>
            <div className="settle-hits">
              {result.milestonesHit.map((m) => (
                <span className="settle-hit" key={`${m.name}-${m.km}`}>
                  <Ico name="flag" size={12} />
                  {m.name}
                  <i>{m.km.toFixed(1)} km</i>
                </span>
              ))}
            </div>
          </div>
        )}

        <div className="settle-today">
          今日累计专注 <b>{today}</b> 分钟 · 连续专注 <b>{streak}</b> 天
        </div>

        {poster && (
          <div className="settle-poster">
            <img src={poster} alt="本次专注成绩卡" />
            <div className="settle-poster-actions">
              <a className="btn btn-primary btn-sm" href={poster} download={`focustrail-${result.routeId}.png`}>
                保存卡片
                <Ico name="download" size={15} />
              </a>
              <button
                type="button"
                className="btn btn-ghost btn-sm"
                onClick={() => sharePoster(poster, result.routeId)}
              >
                系统分享
              </button>
              <button type="button" className="btn btn-ghost btn-sm" onClick={() => setPoster('')}>
                关闭
              </button>
            </div>
          </div>
        )}

        <div className="settle-actions">
          <button
            type="button"
            className="btn btn-primary"
            onClick={() => {
              if (!poster) track('share_card', { routeId: result.routeId });
              setPoster(poster || drawPoster(result));
            }}
          >
            <Ico name="download" size={16} />
            生成分享卡
          </button>
          <div className="settle-secondary">
            <button
              type="button"
              className="btn btn-ghost btn-sm"
              onClick={() => {
                clearResult();
                router.push(`/app/focus/${result.routeId}/`);
              }}
            >
              再来一次
            </button>
            <button
              type="button"
              className="btn btn-ghost btn-sm"
              onClick={() => {
                clearResult();
                router.push('/app/explore/');
              }}
            >
              回到探索
            </button>
          </div>
        </div>
      </div>
    </AppShell>
  );
}