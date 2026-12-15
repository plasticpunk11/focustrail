'use client';

import { useState } from 'react';
import { Ico } from '@/lib/icons';
import { track, isWeChat } from '@/lib/analytics';

type Variant = 'icon' | 'text';

export default function DownloadButton({
  variant = 'icon',
  className = '',
  label = '下载 App',
}: {
  variant?: Variant;
  className?: string;
  label?: string;
}) {
  const [toast, setToast] = useState('');
  const [showWechat, setShowWechat] = useState(false);

  function handleClick() {
    track('download_click', { wechat: isWeChat() });
    if (isWeChat()) {
      setShowWechat(true);
      return;
    }
    setToast('App 即将上架，先用 Web 版体验');
    window.setTimeout(() => setToast(''), 2600);
  }

  return (
    <>
      <button
        type="button"
        className={className}
        onClick={handleClick}
        aria-label={label}
      >
        {variant === 'icon' ? (
          <Ico name="download" size={17} />
        ) : (
          <>
            <span>{label}</span>
            <Ico name="download" size={14} />
          </>
        )}
      </button>
      {toast && <div className="app-toast">{toast}</div>}
      {showWechat && (
        <div className="wechat-guide" onClick={() => setShowWechat(false)}>
          <div className="wechat-guide-arrow" aria-hidden="true">
            <svg width="64" height="64" viewBox="0 0 64 64" fill="none">
              <path
                d="M14 50C28 44 40 32 46 14"
                stroke="currentColor"
                strokeWidth="3"
                strokeLinecap="round"
                strokeDasharray="2 7"
              />
              <path
                d="M38 12h12v12"
                stroke="currentColor"
                strokeWidth="3"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
            </svg>
          </div>
          <div className="wechat-guide-txt">
            <b>点击右上角 · 在浏览器中打开</b>
            <span>微信内暂不能直接下载 App，请用「在浏览器中打开」后再体验完整版。</span>
          </div>
          <button type="button" className="wechat-guide-ok" onClick={() => setShowWechat(false)}>
            我知道了
          </button>
        </div>
      )}
    </>
  );
}