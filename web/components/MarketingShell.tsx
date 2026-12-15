import { Ico } from '@/lib/icons';
import DownloadButton from '@/components/DownloadButton';

export default function MarketingShell({
  children,
  staticHeader = false,
  openHref = '/app/explore/',
}: {
  children: React.ReactNode;
  staticHeader?: boolean;
  openHref?: string;
}) {
  return (
    <div className="marketing-root">
      <header className={`site-header${staticHeader ? ' site-header--static' : ''}`}>
        <a className="site-brand" href="/">
          <span className="mark">
            <Ico name="mountain" size={16} />
          </span>
          FocusTrail
        </a>
        <nav className="site-nav" aria-label="主导航">
          <a href="/#why">为什么</a>
          <a href="/#routes">精选路线</a>
          <a className="site-nav-cta" href={openHref}>
            打开 Web 版
          </a>
          <DownloadButton variant="text" className="site-nav-soon" label="App 即将上架" />
        </nav>
      </header>
      {children}
      <footer className="site-footer">
        <div className="links">
          <a href="/#routes">精选路线</a>
          <a href="/app/explore/">打开 Web 版</a>
          <a href="/privacy/">隐私政策</a>
          <a href="/terms/">用户协议</a>
        </div>
        <span>
          路线数据与影像来自 OpenStreetMap、Wikimedia Commons 等公开来源，署名见各路线页。
        </span>
      </footer>
    </div>
  );
}