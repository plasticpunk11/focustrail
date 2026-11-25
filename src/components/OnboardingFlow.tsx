import React, { useState } from 'react';
import { ArrowRight, Bell, Compass, Mountain } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';
import { SPLASH_ARTWORK } from '../data/routes';

interface OnboardingFlowProps {
  onFinish: () => void;
}

const SLIDES = [
  {
    kicker: 'FOCUSTRAIL · 专注徒步',
    title: '让每一次专注\n都走在真实的路上',
    body: '选择一条真实世界徒步路线。开始专注，屏幕上的旅者便沿 1:1 地图轨迹一步步向前行进。',
    visual: 'splash',
  },
  {
    kicker: '1 分钟 = 100 米',
    title: '温和的断点保留\n不设焦虑惩罚',
    body: '短暂切出 20 秒内无惩罚；中途放弃也会保留已走断点。随时停下扎营，下次从原地继续出发。',
    visual: 'rule',
  },
  {
    kicker: '零门槛 · 本地优先',
    title: '无需注册与定位\n把山野收进你的基地',
    body: '走完路线解锁专属纪念品，陈列在 2.5D 室内基地。专注结束提醒仅作本地提示，不采集任何位置隐私。',
    visual: 'ready',
  },
];

export const OnboardingFlow: React.FC<OnboardingFlowProps> = ({ onFinish }) => {
  const [step, setStep] = useState(0);
  const [notifyAllowed, setNotifyAllowed] = useState(false);

  const current = SLIDES[step];
  const isLast = step === SLIDES.length - 1;

  const handleRequestNotice = () => {
    if ('Notification' in window && Notification.permission === 'default') {
      Notification.requestPermission().finally(() => setNotifyAllowed(true));
    } else {
      setNotifyAllowed(true);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex justify-center bg-[#09090a] text-[#f5f5f3]">
      <div className="relative w-full max-w-[430px] h-[100dvh] flex flex-col justify-between overflow-hidden">
        {/* Background illustration with measured dark scrim */}
        <img
          src={SPLASH_ARTWORK}
          alt="雾林山脊徒步插画"
          referrerPolicy="no-referrer"
          className="absolute inset-0 w-full h-full object-cover opacity-55"
        />
        <div className="absolute inset-0 bg-gradient-to-b from-[#09090a]/75 via-[#09090a]/45 to-[#09090a]" />

        {/* Top bar */}
        <div className="relative z-10 flex items-center justify-between px-6 pt-6">
          <div className="flex items-center gap-2 text-xs tracking-[0.22em] text-white/70">
            <span className="inline-block w-5 h-[1px] bg-white/40" />
            <span>FOCUSTRAIL</span>
          </div>
          <button
            type="button"
            onClick={onFinish}
            className="min-h-[44px] px-2 text-xs text-white/65 hover:text-white transition-colors"
          >
            跳过
          </button>
        </div>

        {/* Center visual stage */}
        <div className="relative z-10 px-6 flex-1 flex flex-col justify-center">
          <AnimatePresence mode="wait">
            <motion.div
              key={step}
              initial={{ opacity: 0, y: 12 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -8 }}
              transition={{ duration: 0.25 }}
              className="space-y-6"
            >
              {current.visual === 'rule' && (
                <div className="p-5 rounded-2xl border border-white/15 bg-black/55 backdrop-blur-md space-y-4">
                  <div className="flex items-center justify-between text-xs text-white/60">
                    <span>专注换算</span>
                    <span className="font-mono-tabular">标准档位</span>
                  </div>
                  <div className="flex items-baseline gap-2">
                    <span className="font-mono-tabular text-3xl font-semibold text-white">25:00</span>
                    <span className="text-xs text-white/60">→</span>
                    <span className="font-mono-tabular text-xl font-medium text-white">2.50 km</span>
                  </div>
                  <div className="w-full h-1 bg-white/15 rounded-full overflow-hidden">
                    <div className="w-3/5 h-full bg-white rounded-full" />
                  </div>
                  <p className="text-xs text-white/60 leading-relaxed">
                    宽限期 20 秒内切出不计分心 · 断点坐标自动保存
                  </p>
                </div>
              )}

              {current.visual === 'ready' && (
                <div className="p-5 rounded-2xl border border-white/15 bg-black/55 backdrop-blur-md space-y-4">
                  <div className="flex items-center gap-3">
                    <div className="w-10 h-10 rounded-xl border border-white/20 flex items-center justify-center">
                      <Mountain className="w-5 h-5 text-white" />
                    </div>
                    <div>
                      <p className="text-sm font-medium text-white">无需定位权限</p>
                      <p className="text-xs text-white/60">纯专注时长驱动 · 零位置采集</p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={handleRequestNotice}
                    className="w-full min-h-[44px] rounded-xl border border-white/20 bg-white/10 hover:bg-white/15 px-4 flex items-center justify-between text-xs text-white transition-colors"
                  >
                    <span className="flex items-center gap-2">
                      <Bell className="w-4 h-4" />
                      <span>{notifyAllowed ? '已开启专注结束提醒' : '开启专注结束通知（可选）'}</span>
                    </span>
                    <span className="text-white/70">{notifyAllowed ? '✓' : '授权'}</span>
                  </button>
                </div>
              )}

              {current.visual === 'splash' && (
                <div className="w-12 h-12 rounded-2xl border border-white/20 bg-white/10 backdrop-blur-md flex items-center justify-center">
                  <Compass className="w-6 h-6 text-white" />
                </div>
              )}
            </motion.div>
          </AnimatePresence>
        </div>

        {/* Bottom editorial copy & CTA matching FocusFlight 2.0 reference */}
        <div className="relative z-10 px-6 pb-10 space-y-6">
          <div className="space-y-2.5">
            <p className="text-[11px] tracking-[0.18em] text-white/60">{current.kicker}</p>
            <h1 className="font-serif-editorial text-[30px] leading-[1.2] font-semibold whitespace-pre-line text-white">
              {current.title}
            </h1>
            <p className="text-sm text-white/70 leading-relaxed max-w-[34ch]">{current.body}</p>
          </div>

          <div className="flex items-center justify-between pt-2">
            {/* Pagination dots */}
            <div className="flex items-center gap-2">
              {SLIDES.map((_, idx) => (
                <button
                  key={idx}
                  type="button"
                  aria-label={`第 ${idx + 1} 页`}
                  onClick={() => setStep(idx)}
                  className={`h-1.5 rounded-full transition-all ${
                    idx === step ? 'w-6 bg-white' : 'w-1.5 bg-white/30'
                  }`}
                />
              ))}
            </div>

            {/* Circular arrow CTA matching uploaded FocusFlight reference */}
            <button
              type="button"
              onClick={() => {
                if (isLast) onFinish();
                else setStep((s) => s + 1);
              }}
              aria-label={isLast ? '进入应用' : '下一步'}
              className="flex items-center gap-2.5 h-12 px-5 rounded-full bg-white text-[#09090a] font-medium text-sm shadow-xl active:scale-95 transition-transform"
            >
              <span>{isLast ? '踏上旅程' : '继续'}</span>
              <ArrowRight className="w-4 h-4" />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
