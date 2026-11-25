import React, { useState } from 'react';
import { Cloud, Download, Moon, RotateCcw, Sun, Trash2, X } from 'lucide-react';
import { useAppStore } from '../store/useAppStore';
import { ConvertRate, MapStyle } from '../types/focustrail';

export const SettingsModal: React.FC = () => {
  const {
    state,
    showSettings,
    setShowSettings,
    updateSettings,
    replayOnboarding,
    resetDemoData,
    restorePurchasesDemo,
  } = useAppStore();

  const [confirmClear, setConfirmClear] = useState(false);
  const [notice, setNotice] = useState<string | null>(null);

  if (!showSettings) return null;

  const { settings } = state;

  const handleExportJson = () => {
    const blob = new Blob([JSON.stringify(state, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `focustrail-export-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    URL.revokeObjectURL(url);
    setNotice('已导出专注与旅程数据 (JSON)');
    setTimeout(() => setNotice(null), 3000);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/65 backdrop-blur-sm flex items-end justify-center"
      onClick={() => setShowSettings(false)}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[90dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between">
          <h2 className="font-serif-editorial text-lg font-semibold">设置</h2>
          <button
            type="button"
            onClick={() => setShowSettings(false)}
            aria-label="关闭设置"
            className="w-9 h-9 rounded-full border border-[var(--hairline)] flex items-center justify-center"
          >
            <X className="w-4 h-4" />
          </button>
        </header>

        <div className="flex-1 overflow-y-auto p-5 space-y-6">
          {notice && (
            <div className="rounded-xl border border-[var(--ink-primary)]/40 bg-[var(--bg-surface)] px-3.5 py-2.5 text-xs">
              {notice}
            </div>
          )}

          {/* 1. Monochrome Theme & Map Style */}
          <section className="space-y-2.5">
            <h3 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">显示与地图</h3>
            <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] divide-y divide-[var(--hairline)] px-4">
              <div className="py-3.5 flex items-center justify-between">
                <span className="text-xs font-medium">极简黑白主题</span>
                <div className="flex rounded-xl border border-[var(--hairline)] overflow-hidden text-xs">
                  <button
                    type="button"
                    onClick={() => updateSettings({ theme: 'dark' })}
                    className={`px-3 py-1.5 flex items-center gap-1 ${
                      settings.theme === 'dark'
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                        : 'text-[var(--ink-muted)]'
                    }`}
                  >
                    <Moon className="w-3 h-3" />
                    <span>深色黑曜</span>
                  </button>
                  <button
                    type="button"
                    onClick={() => updateSettings({ theme: 'light' })}
                    className={`px-3 py-1.5 flex items-center gap-1 ${
                      settings.theme === 'light'
                        ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)]'
                        : 'text-[var(--ink-muted)]'
                    }`}
                  >
                    <Sun className="w-3 h-3" />
                    <span>浅色素纸</span>
                  </button>
                </div>
              </div>

              <div className="py-3.5 space-y-2">
                <span className="text-xs font-medium block">地图瓦片样式</span>
                <div className="grid grid-cols-2 gap-2">
                  {[
                    { k: 'auto' as MapStyle, label: '随主题自适应' },
                    { k: 'satellite' as MapStyle, label: '高清卫星实景' },
                    { k: 'topo' as MapStyle, label: '等高线地形图' },
                    { k: 'osm' as MapStyle, label: 'OSM 标准路网' },
                  ].map((opt) => {
                    const isActive =
                      settings.mapStyle === opt.k ||
                      (opt.k === 'auto' &&
                        (settings.mapStyle === 'carto_dark' ||
                          settings.mapStyle === 'carto_light'));
                    return (
                      <button
                        key={opt.k}
                        type="button"
                        onClick={() => updateSettings({ mapStyle: opt.k })}
                        className={`py-2 px-2 rounded-xl border text-[11px] font-medium whitespace-nowrap ${
                          isActive
                            ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                            : 'border-[var(--hairline)] text-[var(--ink-secondary)]'
                        }`}
                      >
                        {opt.label}
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="py-3.5 flex items-center justify-between">
                <span className="text-xs font-medium">基地微动画</span>
                <button
                  type="button"
                  onClick={() =>
                    updateSettings({
                      animationQuality: settings.animationQuality === 'high' ? 'low' : 'high',
                    })
                  }
                  className="text-xs font-mono-tabular text-[var(--ink-secondary)]"
                >
                  {settings.animationQuality === 'high' ? '开启 (高)' : '节能 (关闭)'}
                </button>
              </div>
            </div>
          </section>

          {/* 2. Focus Settings */}
          <section className="space-y-2.5">
            <h3 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">专注规则</h3>
            <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] divide-y divide-[var(--hairline)] px-4">
              <div className="py-3.5 flex items-center justify-between">
                <span className="text-xs font-medium">换算档位</span>
                <div className="flex gap-1.5">
                  {([50, 100, 200] as ConvertRate[]).map((rate) => (
                    <button
                      key={rate}
                      type="button"
                      onClick={() => updateSettings({ convertRate: rate })}
                      className={`px-2.5 py-1 rounded-lg border text-[11px] font-mono-tabular ${
                        settings.convertRate === rate
                          ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                          : 'border-[var(--hairline)] text-[var(--ink-muted)]'
                      }`}
                    >
                      {rate}m
                    </button>
                  ))}
                </div>
              </div>

              <div className="py-3.5 flex items-center justify-between">
                <span className="text-xs font-medium">每日专注目标</span>
                <div className="flex items-center gap-2 font-mono-tabular text-xs">
                  <button
                    type="button"
                    onClick={() =>
                      updateSettings({
                        dailyGoalMinutes: Math.max(15, settings.dailyGoalMinutes - 15),
                      })
                    }
                    className="w-7 h-7 rounded-lg border border-[var(--hairline)]"
                  >
                    -
                  </button>
                  <span className="w-14 text-center">{settings.dailyGoalMinutes} 分</span>
                  <button
                    type="button"
                    onClick={() =>
                      updateSettings({
                        dailyGoalMinutes: Math.min(240, settings.dailyGoalMinutes + 15),
                      })
                    }
                    className="w-7 h-7 rounded-lg border border-[var(--hairline)]"
                  >
                    +
                  </button>
                </div>
              </div>

              <div className="py-3.5 flex items-center justify-between">
                <span className="text-xs font-medium">切出宽限期</span>
                <div className="flex gap-1.5">
                  {[10, 20, 60, 0].map((sec) => (
                    <button
                      key={sec}
                      type="button"
                      onClick={() => updateSettings({ graceSeconds: sec })}
                      className={`px-2 py-1 rounded-lg border text-[11px] font-mono-tabular ${
                        settings.graceSeconds === sec
                          ? 'bg-[var(--cta-bg)] text-[var(--cta-ink)] border-transparent'
                          : 'border-[var(--hairline)] text-[var(--ink-muted)]'
                      }`}
                    >
                      {sec === 0 ? '关' : `${sec}s`}
                    </button>
                  ))}
                </div>
              </div>
            </div>
          </section>

          {/* 3. Account & Cloud Sync */}
          <section className="space-y-2.5">
            <h3 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">账号与云同步</h3>
            <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-4 space-y-3">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2.5">
                  <Cloud className="w-4 h-4 text-[var(--ink-muted)]" />
                  <div>
                    <p className="text-xs font-medium">
                      {settings.cloudSyncedEmail
                        ? settings.cloudSyncedEmail
                        : '本地单机运行中'}
                    </p>
                    <p className="text-[11px] text-[var(--ink-muted)]">
                      {settings.lastSyncedAt
                        ? `上次同步：${new Date(settings.lastSyncedAt).toLocaleTimeString('zh-CN')}`
                        : '不登录不影响任何核心功能'}
                    </p>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    if (settings.cloudSyncedEmail) {
                      updateSettings({ cloudSyncedEmail: null, lastSyncedAt: null });
                    } else {
                      updateSettings({
                        cloudSyncedEmail: 'walker@focustrail.app',
                        lastSyncedAt: new Date().toISOString(),
                      });
                    }
                  }}
                  className="px-3 py-1.5 rounded-xl border border-[var(--hairline)] text-xs font-medium"
                >
                  {settings.cloudSyncedEmail ? '退出' : '演示登录'}
                </button>
              </div>
            </div>
          </section>

          {/* 4. Data & Other */}
          <section className="space-y-2.5 pb-4">
            <h3 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">数据与关于</h3>
            <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] divide-y divide-[var(--hairline)] px-4">
              <button
                type="button"
                onClick={handleExportJson}
                className="w-full py-3.5 flex items-center justify-between text-xs"
              >
                <span className="flex items-center gap-2">
                  <Download className="w-4 h-4 text-[var(--ink-muted)]" />
                  <span>导出旅程记录 (JSON)</span>
                </span>
                <span className="text-[var(--ink-muted)]">下载</span>
              </button>

              <button
                type="button"
                onClick={replayOnboarding}
                className="w-full py-3.5 flex items-center justify-between text-xs"
              >
                <span className="flex items-center gap-2">
                  <RotateCcw className="w-4 h-4 text-[var(--ink-muted)]" />
                  <span>重看首次引导页</span>
                </span>
                <span className="text-[var(--ink-muted)]">查看</span>
              </button>

              <button
                type="button"
                onClick={() => {
                  const n = restorePurchasesDemo();
                  setNotice(`已验证 ${n} 条已解锁路线权益`);
                }}
                className="w-full py-3.5 flex items-center justify-between text-xs"
              >
                <span>恢复购买</span>
                <span className="text-[var(--ink-muted)]">同步权益</span>
              </button>

              {!confirmClear ? (
                <button
                  type="button"
                  onClick={() => setConfirmClear(true)}
                  className="w-full py-3.5 flex items-center justify-between text-xs text-[var(--ink-muted)]"
                >
                  <span className="flex items-center gap-2">
                    <Trash2 className="w-4 h-4" />
                    <span>重置 Demo 初始数据</span>
                  </span>
                </button>
              ) : (
                <div className="py-3 flex items-center justify-between text-xs">
                  <span>确认重置为初始示例状态？</span>
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={() => setConfirmClear(false)}
                      className="px-2.5 py-1 rounded-lg border border-[var(--hairline)]"
                    >
                      取消
                    </button>
                    <button
                      type="button"
                      onClick={() => {
                        resetDemoData();
                        setConfirmClear(false);
                        setNotice('已重置为初始 Demo 数据');
                      }}
                      className="px-2.5 py-1 rounded-lg bg-[var(--cta-bg)] text-[var(--cta-ink)]"
                    >
                      确认
                    </button>
                  </div>
                </div>
              )}
            </div>

            <p className="text-center text-[10px] text-[var(--ink-muted)] pt-2">
              FocusTrail Demo v1.2 · 纯净无社交 · 隐私零位置采集
            </p>
          </section>
        </div>
      </div>
    </div>
  );
};
