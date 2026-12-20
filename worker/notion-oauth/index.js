// Cloudflare Worker: giữ client_secret của Notion và đổi `code` lấy token.
//
//   GET  /callback   Notion chuyển hướng về đây sau khi người dùng cấp quyền;
//                    trang này mở lại app qua blreader://notion-auth?code=...&state=...
//   POST /token      app gửi {"code": "..."}; Worker đổi lấy token và trả về cho app.
//
// Secrets (đặt bằng `wrangler secret put`): NOTION_CLIENT_ID, NOTION_CLIENT_SECRET.

const NOTION_TOKEN_URL = 'https://api.notion.com/v1/oauth/token';
const APP_SCHEME = 'blreader://notion-auth';

const esc = (s) =>
  String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' },
  });
}

function callbackPage(url) {
  const params = new URLSearchParams();
  for (const key of ['code', 'state', 'error']) {
    const v = url.searchParams.get(key);
    if (v) params.set(key, v);
  }
  const deepLink = `${APP_SCHEME}?${params.toString()}`;
  const html = `<!doctype html>
<html lang="vi"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quay lại Readscape</title>
<style>body{font-family:system-ui,sans-serif;text-align:center;padding:48px 24px}
a{display:inline-block;margin-top:24px;padding:12px 24px;border-radius:999px;background:#7c3aed;color:#fff;text-decoration:none}</style>
</head><body>
<h2>Đang quay lại app...</h2>
<p>Nếu app không tự mở, bấm nút bên dưới.</p>
<a href="${esc(deepLink)}">Mở Readscape</a>
<script>setTimeout(function(){ location.href = ${JSON.stringify(deepLink).replace(/</g, '\\u003c')}; }, 300);</script>
</body></html>`;
  return new Response(html, {
    headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store' },
  });
}

async function exchange(request, env, url) {
  let code;
  try {
    ({ code } = await request.json());
  } catch {
    return json({ message: 'Yêu cầu không hợp lệ.' }, 400);
  }
  if (typeof code !== 'string' || code.length === 0 || code.length > 512) {
    return json({ message: 'Thiếu mã đăng nhập.' }, 400);
  }

  const basic = btoa(`${env.NOTION_CLIENT_ID}:${env.NOTION_CLIENT_SECRET}`);
  const res = await fetch(NOTION_TOKEN_URL, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${basic}`,
      'Content-Type': 'application/json',
      'Notion-Version': '2022-06-28',
    },
    body: JSON.stringify({
      grant_type: 'authorization_code',
      code,
      redirect_uri: `${url.origin}/callback`,
    }),
  });

  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    return json({ message: data.error_description || data.message || 'Notion từ chối mã đăng nhập.' }, res.status);
  }
  // Chỉ trả về những gì app cần.
  return json({
    access_token: data.access_token,
    workspace_name: data.workspace_name ?? null,
    workspace_id: data.workspace_id ?? null,
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === 'GET' && url.pathname === '/callback') return callbackPage(url);
    if (request.method === 'POST' && url.pathname === '/token') return exchange(request, env, url);
    return new Response('Readscape Notion OAuth', { status: 200 });
  },
};