import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: '用户协议',
  description: 'FocusTrail Web 体验版的使用约定。',
  alternates: { canonical: '/terms/' },
};

export default function TermsPage() {
  return (
    <main className="detail">
      <div className="detail-inner">
        <div className="detail-body" style={{ paddingTop: 42 }}>
          <div className="eyebrow">Terms</div>
          <h1 style={{ fontSize: 30, letterSpacing: '-0.02em', marginTop: 8 }}>用户协议</h1>
          <p className="detail-intro">
            使用 FocusTrail 网页体验版即表示你理解并接受以下约定。
          </p>
          <div className="sectlabel">体验性质</div>
          <p className="sub">
            网页版是核心体验的轻量版本，用于了解产品；完整的旅程管理、收集与组队功能在
            FocusTrail App 中提供。
          </p>
          <div className="sectlabel">路线数据</div>
          <p className="sub">
            路线轨迹、里程与海拔来自公开数据与人工整理，仅供专注体验与行程参考。
            真实徒步请以专业轨迹、现场标识与实时气象为准，并为自己的户外决策负责。
          </p>
          <div className="sectlabel">内容与署名</div>
          <p className="sub">
            路线封面照片按原授权使用并在页面署名。地图由 OpenFreeMap 提供，
            数据版权归 OpenStreetMap 贡献者。
          </p>
          <div className="sectlabel">变更</div>
          <p className="sub">体验范围与条款可能随产品迭代调整，调整后在本页更新。</p>
          <a className="btn btn-ghost btn-sm" href="/" style={{ marginTop: 26 }}>
            返回首页
          </a>
        </div>
      </div>
    </main>
  );
}