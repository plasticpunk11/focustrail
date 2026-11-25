import React, { useState } from 'react';
import { Check, Lock, RotateCcw, Sparkles, X } from 'lucide-react';
import { ROUTES } from '../data/routes';
import { useAppStore } from '../store/useAppStore';

export const StoreModal: React.FC = () => {
  const {
    state,
    showStore,
    setShowStore,
    isRouteUnlocked,
    unlockRoute,
    activateProDemo,
    restorePurchasesDemo,
    openRouteDetail,
  } = useAppStore();

  const [billingCycle, setBillingCycle] = useState<'annual' | 'monthly'>('annual');
  const [toast, setToast] = useState<string | null>(null);

  if (!showStore) return null;

  const paidRoutes = ROUTES.filter((r) => r.priceType !== 'free');
  const freeRoutes = ROUTES.filter((r) => r.priceType === 'free');

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 3000);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-black/65 backdrop-blur-sm flex items-end justify-center"
      onClick={() => setShowStore(false)}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[430px] max-h-[90dvh] rounded-t-3xl border-t border-[var(--hairline)] bg-[var(--bg-canvas)] flex flex-col overflow-hidden"
      >
        <header className="px-5 py-4 border-b border-[var(--hairline)] flex items-center justify-between">
          <div>
            <p className="text-[11px] text-[var(--ink-muted)]">路线与会员权益</p>
            <h2 className="font-serif-editorial text-lg font-semibold">山野商店</h2>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => {
                const count = restorePurchasesDemo();
                notify(`已恢复本地与商店权益（共 ${count} 条已解锁路线）`);
              }}
              className="text-xs text-[var(--ink-muted)] hover:text-[var(--ink-primary)] flex items-center gap-1 px-2 py-1"
            >
              <RotateCcw className="w-3 h-3" />
              <span>恢复购买</span>
            </button>
            <button
              type="button"
              onClick={() => setShowStore(false)}
              aria-label="关闭商店"
              className="w-9 h-9 rounded-full border border-[var(--hairline)] flex items-center justify-center"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </header>

        <div className="flex-1 overflow-y-auto p-5 space-y-6">
          {toast && (
            <div className="rounded-xl border border-[var(--ink-primary)]/40 bg-[var(--bg-surface)] px-3.5 py-2.5 text-xs">
              {toast}
            </div>
          )}

          {/* Pro Subscription Card */}
          <section className="rounded-3xl border border-[var(--ink-primary)]/35 bg-[var(--bg-surface)] p-5 space-y-4">
            <div className="flex items-start justify-between">
              <div className="space-y-1">
                <span className="text-[11px] tracking-[0.14em] text-[var(--ink-muted)]">
                  FOCUSTRAIL PRO
                </span>
                <h3 className="font-serif-editorial text-xl font-semibold">
                  全境山野通行证
                </h3>
              </div>
              <Sparkles className="w-5 h-5" />
            </div>

            <ul className="space-y-1.5 text-xs text-[var(--ink-secondary)]">
              <li>· 解锁全部精品与 Pro 专属路线</li>
              <li>· 无限搁置同时行进的旅程数（免费版上限 3 条）</li>
              <li>· 完整旅程分段报告与高清分享海报</li>
            </ul>

            {!state.isPro && (
              <div className="grid grid-cols-2 gap-2 pt-1">
                <button
                  type="button"
                  onClick={() => setBillingCycle('annual')}
                  className={`p-3 rounded-2xl border text-left transition-colors ${
                    billingCycle === 'annual'
                      ? 'border-[var(--ink-primary)] bg-[var(--bg-elevated)]'
                      : 'border-[var(--hairline)]'
                  }`}
                >
                  <p className="text-xs font-semibold">年付 · 首年 ¥45</p>
                  <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">次年起 ¥68/年</p>
                </button>
                <button
                  type="button"
                  onClick={() => setBillingCycle('monthly')}
                  className={`p-3 rounded-2xl border text-left transition-colors ${
                    billingCycle === 'monthly'
                      ? 'border-[var(--ink-primary)] bg-[var(--bg-elevated)]'
                      : 'border-[var(--hairline)]'
                  }`}
                >
                  <p className="text-xs font-semibold">月付 · ¥18/月</p>
                  <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">随时可取消</p>
                </button>
              </div>
            )}

            <button
              type="button"
              disabled={state.isPro}
              onClick={() => {
                activateProDemo();
                notify('已开启 FocusTrail Pro（Demo 演示权限已激活）');
              }}
              className="w-full h-11 rounded-2xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-xs font-medium disabled:opacity-60"
            >
              {state.isPro ? '已激活 Pro 全境通行证 ✓' : '免费试用 7 天并开通（Demo 演示）'}
            </button>
            <p className="text-[10px] text-[var(--ink-muted)] text-center">
              7 天免费试用，到期前 24 小时可随时取消，不产生自动扣费（Demo 本地模拟）
            </p>
          </section>

          {/* Single Route IAP */}
          <section className="space-y-3">
            <h3 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">
              精品路线买断
            </h3>
            <div className="space-y-2.5">
              {paidRoutes.map((r) => {
                const unlocked = isRouteUnlocked(r);
                return (
                  <div
                    key={r.id}
                    className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] p-3.5 flex items-center justify-between gap-3"
                  >
                    <div
                      onClick={() => {
                        setShowStore(false);
                        openRouteDetail(r.id);
                      }}
                      className="min-w-0 flex-1 cursor-pointer"
                    >
                      <p className="font-serif-editorial text-sm font-semibold truncate">
                        {r.name}
                      </p>
                      <p className="text-[11px] text-[var(--ink-muted)] mt-0.5">
                        {r.region} · {r.distanceKm} km
                      </p>
                    </div>

                    {unlocked ? (
                      <span className="text-xs text-[var(--ink-muted)] flex items-center gap-1 shrink-0">
                        <Check className="w-3.5 h-3.5" />
                        <span>已解锁</span>
                      </span>
                    ) : r.priceType === 'pro' ? (
                      <button
                        type="button"
                        onClick={() => {
                          activateProDemo();
                          notify('Pro 已激活，库拉冈日雪山环线已解锁');
                        }}
                        className="px-3 py-1.5 rounded-xl border border-[var(--hairline)] text-[11px] font-medium shrink-0"
                      >
                        Pro 专属
                      </button>
                    ) : (
                      <button
                        type="button"
                        onClick={() => {
                          unlockRoute(r.id);
                          notify(`已解锁「${r.name}」`);
                        }}
                        className="px-3 py-1.5 rounded-xl bg-[var(--cta-bg)] text-[var(--cta-ink)] text-[11px] font-medium flex items-center gap-1 shrink-0"
                      >
                        <Lock className="w-3 h-3" />
                        <span>¥{r.priceYuan}</span>
                      </button>
                    )}
                  </div>
                );
              })}
            </div>
          </section>

          {/* Free Routes Zone */}
          <section className="space-y-2.5 pb-4">
            <h3 className="text-xs font-medium text-[var(--ink-muted)] tracking-wider">
              免费开放路线 ({freeRoutes.length} 条)
            </h3>
            <div className="rounded-2xl border border-[var(--hairline)] bg-[var(--bg-surface)] divide-y divide-[var(--hairline)] px-4">
              {freeRoutes.map((r) => (
                <button
                  key={r.id}
                  type="button"
                  onClick={() => {
                    setShowStore(false);
                    openRouteDetail(r.id);
                  }}
                  className="w-full py-3 flex items-center justify-between text-left text-xs"
                >
                  <span className="font-medium">{r.name}</span>
                  <span className="font-mono-tabular text-[var(--ink-muted)]">
                    {r.distanceKm} km · 免费
                  </span>
                </button>
              ))}
            </div>
          </section>
        </div>
      </div>
    </div>
  );
};
