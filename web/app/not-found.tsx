import { Ico } from '@/lib/icons';

export default function NotFound() {
  return (
    <main className="notfound">
      <Ico name="compass" size={34} />
      <h1>这条路暂时找不到</h1>
      <p>链接可能已变更，回到探索页重新挑一条真实路线。</p>
      <a className="btn btn-primary" href="/explore/">
        去探索路线
      </a>
    </main>
  );
}