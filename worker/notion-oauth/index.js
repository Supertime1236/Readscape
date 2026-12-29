// Cloudflare Worker: giữ client_secret của Notion và đổi `code` lấy token.
//
//   GET  /callback   Notion chuyển hướng về đây sau khi người dùng cấp quyền;
//                    trang này mở lại app qua blreader://notion-auth?code=...&state=...
//   POST /token      app gửi {"code": "..."}; Worker đổi lấy token và trả về cho app.
//
//   POST /v1/chat/completions   AI miễn phí dựng sẵn (định dạng OpenAI) để app không bắt người dùng nhập key.
//   GET  /v1/models             danh sách model giả, cho màn Cài đặt.
//
// Secrets (đặt bằng `wrangler secret put`):
//   NOTION_CLIENT_ID, NOTION_CLIENT_SECRET
//   APP_TOKEN   chuỗi bí mật app gửi kèm khi gọi AI (header Authorization: Bearer <APP_TOKEN>).
//               Không đặt thì AI dựng sẵn bị TẮT (trả 503).
// AI: mặc định dùng Workers AI (binding `AI`, miễn phí, hạn mức ngày nhỏ). Đặt thêm
// GROQ_API_KEY (miễn phí) để dùng Groq với hạn mức lớn hơn; GROQ_MODEL tuỳ chọn.
//
// Giới hạn tần suất:
//   - Nếu có binding `RATE_LIMITER` (Cloudflare Rate Limiting) thì dùng nó, khoá theo IP.
//   - Không có thì dùng bộ đếm trong bộ nhớ của từng isolate (yếu hơn, nhưng vẫn chặn spam đơn giản).

const NOTION_TOKEN_URL = 'https://api.notion.com/v1/oauth/token';
const APP_SCHEME = 'blreader://notion-auth';

const esc = (s) =>
  String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

function json(body, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store', ...extraHeaders },
  });
}

// ------------------------------------------------------------ chống lạm dụng
const WINDOW_MS = 60_000;
const MAX_PER_WINDOW = 20; // số lần gọi mỗi IP mỗi phút (bộ đếm trong bộ nhớ)
const MAX_BODY_BYTES = 32 * 1024;
const hits = new Map();

function localLimited(key) {
  const now = Date.now();
  if (hits.size > 5000) {
    for (const [k, v] of hits) if (now - v.start > WINDOW_MS) hits.delete(k);
  }
  const h = hits.get(key);
  if (!h || now - h.start > WINDOW_MS) {
    hits.set(key, { start: now, n: 1 });
    return false;
  }
  h.n += 1;
  return h.n > MAX_PER_WINDOW;
}

/** true nếu IP này đang gọi quá nhiều. */
async function limited(env, request) {
  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  if (env.RATE_LIMITER && typeof env.RATE_LIMITER.limit === 'function') {
    try {
      const { success } = await env.RATE_LIMITER.limit({ key: ip });
      return !success;
    } catch (_) {
      // binding lỗi thì rơi xuống bộ đếm cục bộ
    }
  }
  return localLimited(ip);
}

function bearer(request) {
  const h = request.headers.get('Authorization') || '';
  return h.startsWith('Bearer ') ? h.slice(7).trim() : '';
}

function safeEqual(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string' || a.length !== b.length) return false;
  let r = 0;
  for (let i = 0; i < a.length; i++) r |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return r === 0;
}

function tooLarge(request) {
  const len = Number(request.headers.get('Content-Length'));
  return Number.isFinite(len) && len > MAX_BODY_BYTES;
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
  if (tooLarge(request)) return json({ message: 'Yêu cầu quá lớn.' }, 413);
  if (await limited(env, request)) {
    return json({ message: 'Quá nhiều yêu cầu. Thử lại sau.' }, 429, { 'Retry-After': '60' });
  }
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

// ---------------------------------------------------------------- AI dựng sẵn
const MAX_MESSAGES = 6;
const MAX_CHARS = 6000;
const MAX_TOKENS = 500;

async function chat(request, env) {
  // 1. Tắt hẳn nếu chưa cấu hình APP_TOKEN: không để AI mở cho mọi người.
  if (!env.APP_TOKEN) return json({ error: { message: 'Máy chủ chưa bật AI.' } }, 503);

  // 2. Giới hạn tần suất trước, để không ai dò token được nhanh.
  if (await limited(env, request)) {
    return json({ error: { message: 'Quá nhiều yêu cầu. Thử lại sau.' } }, 429, { 'Retry-After': '60' });
  }

  // 3. Xác thực.
  if (!safeEqual(bearer(request), env.APP_TOKEN)) {
    return json({ error: { message: 'Không được phép.' } }, 401);
  }

  if (tooLarge(request)) return json({ error: { message: 'Yêu cầu quá lớn.' } }, 413);

  let body;
  try {
    body = await request.json();
  } catch {
    return json({ error: { message: 'Yêu cầu không hợp lệ.' } }, 400);
  }
  const messages = (Array.isArray(body.messages) ? body.messages : [])
    .filter((m) => m && ['system', 'user', 'assistant'].includes(m.role) && typeof m.content === 'string')
    .slice(0, MAX_MESSAGES)
    .map((m) => ({ role: m.role, content: m.content.slice(0, MAX_CHARS) }));
  if (messages.length === 0) return json({ error: { message: 'Thiếu nội dung.' } }, 400);

  const max_tokens = Math.min(Number(body.max_tokens) || 400, MAX_TOKENS);
  const temperature = Math.min(Math.max(Number(body.temperature) || 0.3, 0), 1);

  let text;
  try {
    if (env.GROQ_API_KEY) {
      const res = await fetch('https://api.groq.com/openai/v1/chat/completions', {
        method: 'POST',
        headers: { Authorization: `Bearer ${env.GROQ_API_KEY}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({
          model: env.GROQ_MODEL || 'openai/gpt-oss-20b',
          messages,
          max_tokens,
          temperature,
          reasoning_effort: 'low',
        }),
      });
      const data = await res.json().catch(() => ({}));
      if (!res.ok) return json({ error: { message: data?.error?.message || 'AI tạm thời không dùng được.' } }, res.status);
      text = data?.choices?.[0]?.message?.content;
    } else if (env.AI) {
      const out = await env.AI.run('@cf/meta/llama-3.1-8b-instruct', { messages, max_tokens, temperature });
      text = out?.response;
    } else {
      return json({ error: { message: 'Máy chủ chưa bật AI.' } }, 503);
    }
  } catch (e) {
    return json({ error: { message: 'AI tạm thời không dùng được.' } }, 503);
  }
  if (!text) return json({ error: { message: 'AI không trả về nội dung.' } }, 502);

  return json({
    object: 'chat.completion',
    choices: [{ index: 0, message: { role: 'assistant', content: String(text).trim() }, finish_reason: 'stop' }],
  });
}

// Danh mục truyện chung: đọc database gốc bằng token riêng của chủ app.
// Chỉ trả các trường công khai, không trả ghi chú hay tiến độ đọc.
let catalogCache = { at: 0, items: null };

async function catalog(env) {
  if (!env.NOTION_CATALOG_TOKEN || !env.CATALOG_DATABASE_ID) {
    return json({ error: { message: 'Máy chủ chưa cấu hình danh mục.' } }, 503);
  }
  if (catalogCache.items && Date.now() - catalogCache.at < 6 * 3600 * 1000) {
    return json({ items: catalogCache.items });
  }
  const text = (p) => (p?.title || p?.rich_text || []).map((t) => t.plain_text).join('').trim();
  const items = [];
  let cursor;
  // Tối đa 45 trang (4500 bộ): giới hạn số request con của Worker.
  for (let page = 0; page < 45; page++) {
    const res = await fetch(`https://api.notion.com/v1/databases/${env.CATALOG_DATABASE_ID}/query`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${env.NOTION_CATALOG_TOKEN}`,
        'Notion-Version': '2022-06-28',
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ page_size: 100, start_cursor: cursor }),
    });
    if (!res.ok) return json({ error: { message: 'Không đọc được danh mục.' } }, 502);
    const data = await res.json();
    for (const row of data.results) {
      const p = row.properties;
      const title = text(Object.values(p).find((v) => v.type === 'title'));
      if (!title) continue;
      items.push({
        title,
        author: text(p.Author) || null,
        genres: (p.Genres?.multi_select || []).map((g) => g.name),
        type: p.Category?.select?.name || null,
        chapters: p.Chapters?.number ?? null,
        cover: row.cover?.external?.url || null,
        url: p.URL?.url || null,
      });
    }
    if (!data.has_more) break;
    cursor = data.next_cursor;
  }
  catalogCache = { at: Date.now(), items };
  return json({ items });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === 'GET' && url.pathname === '/callback') return callbackPage(url);
    if (request.method === 'GET' && url.pathname === '/catalog') return catalog(env);
    if (request.method === 'POST' && url.pathname === '/token') return exchange(request, env, url);
    if (request.method === 'POST' && url.pathname === '/v1/chat/completions') return chat(request, env);
    if (request.method === 'GET' && url.pathname === '/v1/models') {
      return json({ object: 'list', data: [{ id: 'readscape-free', object: 'model' }] });
    }
    return new Response('Readscape Notion OAuth', { status: 200 });
  },
};
