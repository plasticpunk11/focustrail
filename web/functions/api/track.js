// Cloudflare Pages Function —— 轻量自定义事件接收端（P3 归因埋点）。
// 纯记录：把事件写入 Workers Logs（wrangler pages deployment tail 可实时查看），不做持久化存储。
// 路由：POST /api/track
export async function onRequestPost({ request }) {
  try {
    const data = await request.json();
    const enriched = {
      ...data,
      country: request.cf?.country ?? null,
      colo: request.cf?.colo ?? null,
      ua: request.headers.get('user-agent') || '',
    };
    console.log('[track]', JSON.stringify(enriched));
  } catch {
    /* malformed payload: ignore */
  }
  return new Response(null, {
    status: 204,
    headers: {
      'access-control-allow-origin': '*',
      'cache-control': 'no-store',
    },
  });
}

export async function onRequestOptions() {
  return new Response(null, {
    status: 204,
    headers: {
      'access-control-allow-origin': '*',
      'access-control-allow-methods': 'POST, OPTIONS',
      'access-control-allow-headers': 'content-type',
      'cache-control': 'no-store',
    },
  });
}