// PWP 60-day tracker API: email + password sign-in, progress sync in Workers KV.
const enc = new TextEncoder();
const json = (o, s = 200) => new Response(JSON.stringify(o), { status: s, headers: { "content-type": "application/json", "cache-control": "no-store" } });
const b64 = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf)));
const unb64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
const rand = (n) => b64(crypto.getRandomValues(new Uint8Array(n))).replace(/[+/=]/g, "x");

async function hash(pw, salt) {
  const key = await crypto.subtle.importKey("raw", enc.encode(pw), "PBKDF2", false, ["deriveBits"]);
  const bits = await crypto.subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt, iterations: 100000 }, key, 256);
  return b64(bits);
}
const norm = (e) => String(e || "").trim().toLowerCase();
const validEmail = (e) => /^[^@\s]{1,64}@[^@\s]{1,255}\.[^@\s]{2,}$/.test(e);

async function newSession(env, email) {
  const t = rand(32);
  await env.KV.put("s:" + t, email, { expirationTtl: 60 * 60 * 24 * 180 });
  return t;
}
async function auth(req, env) {
  const t = (req.headers.get("authorization") || "").replace(/^Bearer /, "");
  if (!t) return null;
  return await env.KV.get("s:" + t);
}
// progress map: key -> signed timestamp. +ts = done at ts, -ts = un-done at ts. Newest wins.
function merge(a, b) {
  const out = { ...a };
  for (const [k, v] of Object.entries(b || {})) {
    if (typeof v !== "number") continue;
    if (!(k in out) || Math.abs(v) > Math.abs(out[k])) out[k] = v;
  }
  return out;
}

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    const p = url.pathname;
    if (!p.startsWith("/api/")) return env.ASSETS.fetch(req);
    try {
      if (req.method === "POST" && (p === "/api/register" || p === "/api/login")) {
        const body = await req.json().catch(() => ({}));
        const email = norm(body.email), pw = String(body.password || "");
        if (!validEmail(email)) return json({ error: "Enter a valid email." }, 400);
        if (pw.length < 8 || pw.length > 200) return json({ error: "Password must be at least 8 characters." }, 400);
        const ukey = "u:" + email;
        const existing = await env.KV.get(ukey, "json");
        if (p === "/api/register") {
          if (existing) return json({ error: "An account with this email already exists. Sign in instead." }, 409);
          const salt = crypto.getRandomValues(new Uint8Array(16));
          await env.KV.put(ukey, JSON.stringify({ salt: b64(salt), h: await hash(pw, salt), created: Date.now() }));
          return json({ token: await newSession(env, email), email });
        }
        if (!existing) return json({ error: "Wrong email or password." }, 401);
        const h = await hash(pw, unb64(existing.salt));
        if (h !== existing.h) return json({ error: "Wrong email or password." }, 401);
        return json({ token: await newSession(env, email), email });
      }
      const email = await auth(req, env);
      if (!email) return json({ error: "Not signed in." }, 401);
      if (p === "/api/progress" && req.method === "GET") {
        return json({ email, progress: (await env.KV.get("d:" + email, "json")) || {} });
      }
      if (p === "/api/progress" && req.method === "PUT") {
        const body = await req.json().catch(() => ({}));
        const cur = (await env.KV.get("d:" + email, "json")) || {};
        const merged = merge(cur, body.progress);
        await env.KV.put("d:" + email, JSON.stringify(merged));
        return json({ progress: merged });
      }
      if (p === "/api/logout" && req.method === "POST") {
        const t = (req.headers.get("authorization") || "").replace(/^Bearer /, "");
        await env.KV.delete("s:" + t);
        return json({ ok: true });
      }
      return json({ error: "Not found" }, 404);
    } catch (e) {
      return json({ error: "Server error" }, 500);
    }
  },
};
