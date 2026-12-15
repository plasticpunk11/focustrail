import type { Metadata } from 'next';
import { Ico } from '@/lib/icons';
import MarketingShell from '@/components/MarketingShell';
import { routeById } from '@/lib/catalog';
import { coverSrc, formatKm } from '@/lib/format';

export const metadata: Metadata = {
  title: '用专注走完一段真实山脊 · 免下载体验',
  description:
    '把一段真实徒步拆成可专注的里程：每专注 1 分钟前进 100 米。真 3D 地形、真实山脊轨迹，点击即开、免下载。',
  alternates: { canonical: '/' },
};

const FEATURED = [
  'wugongshan-classic',
  'camino-frances',
  'fuji-yoshida',
  'everest-ebc',
  'tour-du-mont-blanc',
  'inca-trail',
];

export default function Home() {
  const featured = FEATURED.map((id) => routeById(id)).filter(Boolean);

  return (
    <MarketingShell>
      <main className="home">
        <section className="home-hero">
          <div>
            <span className="home-kicker">
              <i className="dot" />
              免下载 · 点击即开 · 真实路线
            </span>
            <h1>
              用专注，
              <br />
              走完一段
              <br />
              <em>真实山脊</em>
            </h1>
            <p className="home-lead">
              把一次徒步拆成可专注的里程：每专注 1 分钟，就前进 100 米。
              真 3D 地形跟着你的进度推进，走到终点那一刻，山脊是你一寸一寸走完的。
            </p>
            <div className="home-ctas">
              <a className="btn btn-primary" href="/app/explore/">
                打开 Web 版
                <Ico name="arrowRight" size={16} />
              </a>
              <a className="btn btn-ghost" href="/#routes">
                先看看路线
              </a>
            </div>
            <div className="home-stats">
              <div>
                <b>36</b>
                <span>条真实徒步路线</span>
              </div>
              <div>
                <b>100 m</b>
                <span>每专注 1 分钟</span>
              </div>
              <div>
                <b>3D</b>
                <span>真实地形起伏</span>
              </div>
            </div>
          </div>

          <div className="home-shot">
            <img
              src="/img/hero-3d.webp"
              alt="真 3D 地形中的武功山山脊路线"
              width={1440}
              height={1012}
              fetchPriority="high"
            />
            <span className="tag">
              <Ico name="mountain" size={14} />
              真 3D · setTerrain · 实时跟随
            </span>
          </div>
        </section>

        <section className="home-band" id="why">
          <div className="band-head">
            <div>
              <div className="eyebrow">Why FocusTrail</div>
              <h2>不是计时器，是一段真的路</h2>
            </div>
            <p>
              专注不再是抽象的倒计时。你面对的是真实轨迹、真实海拔与真实地名，
              每一分钟都能看见自己往前挪了一小段。
            </p>
          </div>
          <div className="value-grid">
            <article className="value-card">
              <span className="num">
                <Ico name="compass" size={18} />
              </span>
              <h3>真实轨迹，不是占位图</h3>
              <p>
                36 条路线来自真实徒步轨迹与公开数据，起终点、途经点、里程碑都按真实里程排布，
                走到哪一眼就能对上。
              </p>
            </article>
            <article className="value-card">
              <span className="num">
                <Ico name="timer" size={18} />
              </span>
              <h3>里程与专注一一对应</h3>
              <p>
                倒计时、正计时、番茄三种节奏，专注多久就前进多远。停下来，进度就停在原地，
                随时可以接着走。
              </p>
            </article>
            <article className="value-card">
              <span className="num">
                <Ico name="mountain" size={18} />
              </span>
              <h3>真 3D 地形跟着你</h3>
              <p>
                倾斜的山体、真实高程阴影与随行进转向的镜头。低端设备自动降级为 2D，
                计时与路线仍然完整可用。
              </p>
            </article>
          </div>
        </section>

        <section className="home-band" id="routes">
          <div className="band-head">
            <div>
              <div className="eyebrow">Curated Routes</div>
              <h2>先挑一段想走的路</h2>
            </div>
            <p>从一日山野到朝圣长线，按地区与难度在探索页一次看全。</p>
          </div>
          <div className="home-routes">
            {featured.map((route) =>
              route ? (
                <a className="home-route" key={route.id} href={`/routes/${route.id}/`}>
                  <div className="im">
                    <img
                      src={coverSrc(route.id, 480)}
                      alt={`${route.name}实景封面`}
                      loading="lazy"
                      width={480}
                      height={600}
                    />
                  </div>
                  <div className="bd">
                    <div className="rg">{route.region}</div>
                    <b>{route.name}</b>
                    <div className="meta">
                      {formatKm(route.distanceKm)} km · 难度 {route.difficulty}
                    </div>
                    <div className="hook">{route.intro}</div>
                  </div>
                </a>
              ) : null,
            )}
          </div>
        </section>

        <section className="cta-band">
          <div className="cta-inner">
            <div>
              <h2>不用下载，先走一段看看</h2>
              <p>
                打开网页就能进入真 3D 山脊。走完一段、生成你的成绩卡，
                再决定要不要把完整旅程装进口袋。
              </p>
            </div>
            <a className="btn" href="/app/explore/">
              打开 Web 版
              <Ico name="arrowRight" size={16} />
            </a>
          </div>
        </section>
      </main>
    </MarketingShell>
  );
}