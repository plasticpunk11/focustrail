/**
 * CORS 白名单（B10b）。
 *
 * 允许来源：
 *   - `ALLOWED_ORIGINS`（逗号分隔）显式列出的 origin；
 *   - 未配置时默认只允许上线 web 域名 `https://focustrail-web.pages.dev`；
 *   - 本地开发预览：`http://localhost:<port>` / `http://127.0.0.1:<port>`。
 * 不在白名单内的 Origin 不返回 `Access-Control-Allow-Origin`，浏览器侧会拦截。
 */

export const DEFAULT_ALLOWED_ORIGINS: readonly string[] = ['https://focustrail-web.pages.dev'];

const LOCAL_DEV_ORIGIN = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;

export function parseAllowedOrigins(raw: string | undefined): string[] {
  const list = (raw ?? '')
    .split(',')
    .map((value) => value.trim())
    .filter((value) => value.length > 0);
  return list.length > 0 ? list : [...DEFAULT_ALLOWED_ORIGINS];
}

export function isAllowedOrigin(origin: string, allowed: readonly string[]): boolean {
  if (allowed.includes(origin)) return true;
  return LOCAL_DEV_ORIGIN.test(origin);
}

export function corsHeaders(origin: string | null, allowed: readonly string[]): Record<string, string> {
  const headers: Record<string, string> = {
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    Vary: 'Origin',
  };
  if (origin && isAllowedOrigin(origin, allowed)) {
    headers['Access-Control-Allow-Origin'] = origin;
  }
  return headers;
}
