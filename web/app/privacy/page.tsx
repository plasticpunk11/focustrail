import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: '隐私政策',
  description: 'FocusTrail Web 体验版如何处理你的数据。',
  alternates: { canonical: '/privacy/' },
};

export default function PrivacyPage() {
  return (
    <main className="detail">
      <div className="detail-inner">
        <div className="detail-body" style={{ paddingTop: 42 }}>
          <div className="eyebrow">Privacy</div>
          <h1 style={{ fontSize: 30, letterSpacing: '-0.02em', marginTop: 8 }}>隐私政策</h1>
          <p className="detail-intro">
            这份政策适用于 FocusTrail 的网页体验版（当前仅服务海外与港澳台地区）。
            Web 版无需注册账号，核心体验在你自己的浏览器中完成。
          </p>
          <div className="sectlabel">我们收集什么</div>
          <p className="sub">
            V1 不收集账号信息，不上传你的专注记录。专注进度、已完成的路线与偏好设置保存在浏览器
            localStorage 中，清除浏览器数据即会删除。
          </p>
          <div className="sectlabel">基础访问统计</div>
          <p className="sub">
            上线后可能使用不依赖 Cookie 的访问统计，仅记录页面访问与下载按钮点击等聚合事件，
            用于判断体验是否值得继续投入，不用于跨站追踪。
          </p>
          <div className="sectlabel">第三方资源</div>
          <p className="sub">
            地图瓦片与高程数据来自 OpenFreeMap 与公开 DEM 源，请求会携带常规网络信息（IP、UA）。
            路线封面照片来自 Wikimedia Commons / Pexels 等公开图库，署名见各路线页。
          </p>
          <div className="sectlabel">联系我们</div>
          <p className="sub">
            如对数据处理有疑问，可通过 App 内反馈渠道联系我们。政策更新时会在此页说明。
          </p>
          <a className="btn btn-ghost btn-sm" href="/" style={{ marginTop: 26 }}>
            返回首页
          </a>
        </div>
      </div>
    </main>
  );
}