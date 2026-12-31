const answer = (data, status = 200) => Response.json(data, { status });
const number = (value, fallback) => Number(value) || fallback;
const ipOf = (request) => request.headers.get("CF-Connecting-IP") || "unknown";

function html(title, body, status = 200, cookie) {
  const headers = { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store", "Referrer-Policy": "no-referrer" };
  if (cookie) headers["Set-Cookie"] = cookie;
  return new Response(
    `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title}</title>
<style>
body{margin:0;min-height:100vh;display:grid;place-items:center;background:#08080a;color:#f4f4f6;font-family:system-ui,sans-serif;text-align:center}
main{width:min(90vw,440px);padding:28px;border:1px solid #2a2a2e;border-radius:20px}
code,pre{display:block;margin:16px 0;padding:14px;background:#141416;border-radius:12px;word-break:break-all;white-space:pre-wrap;user-select:all;text-align:left}
input{box-sizing:border-box;width:100%;margin:6px 0;padding:12px;border:1px solid #2a2a2e;border-radius:12px;background:#141416;color:#fff;font-size:16px}
button,a.go{box-sizing:border-box;display:block;width:100%;margin:8px 0;padding:14px;border:0;border-radius:12px;background:#fff;color:#000;font-size:16px;font-weight:700;text-decoration:none}
p{color:#8a8a92}
</style>
<main><h2>${title}</h2>${body}</main>`,
    { status, headers }
  );
}

const note = (title, message, status = 200) => html(title, `<p>${message}</p>`, status);
const refused = () => note("Not accepted", "Press Get key in the script again and finish every step.", 403);

const keyPage = (key, hours) =>
  html(
    "Your key",
    `<p>Copy it now. It works for ${hours} hours.</p><code id="k">${key}</code><button onclick="navigator.clipboard.writeText(document.getElementById('k').textContent).then(()=>this.textContent='Copied')">Copy key</button>`,
    200,
    "cr=; Path=/; Max-Age=0; HttpOnly; Secure; SameSite=Lax"
  );

const stepPage = (step, total, cookie) =>
  html(`Step ${step + 1} of ${total}`, `<p>Finish this step to continue to your key. Stay in this browser.</p><a class="go" href="/go">Continue</a>`, 200, cookie);

const providers = {
  linkvertise: {
    ready: (env) => env.LINKVERTISE_LINK && env.LINKVERTISE_TOKEN,
    async start(url, env) {
      return env.LINKVERTISE_LINK;
    },
    async proved(url, env) {
      const hash = url.searchParams.get("hash") || "";
      if (!/^[A-Za-z0-9]{32,128}$/.test(hash)) return false;
      const check = "https://publisher.linkvertise.com/api/v1/anti_bypassing?token=" + encodeURIComponent(env.LINKVERTISE_TOKEN) + "&hash=" + hash;
      const reply = await fetch(check, { method: "POST" });
      return reply.ok && /\btrue\b/i.test(await reply.text());
    },
  },
  lootlabs: {
    ready: (env) => env.LOOTLABS_LINK && env.LOOTLABS_TOKEN,
    async start(url, env, session) {
      const reply = await fetch("https://creators.lootlabs.gg/api/public/url_encryptor", {
        method: "POST",
        headers: { "Content-Type": "application/json", Authorization: "Bearer " + env.LOOTLABS_TOKEN },
        body: JSON.stringify({ destination_url: url.origin + "/done/lootlabs?ticket=" + session.ticket, api_token: env.LOOTLABS_TOKEN }),
      });
      const data = await reply.json().catch(() => null);
      if (!data || data.type === "error" || typeof data.message !== "string") return null;
      return env.LOOTLABS_LINK + (env.LOOTLABS_LINK.includes("?") ? "&" : "?") + "data=" + data.message;
    },
    async proved(url, env, session) {
      return Boolean(session.ticket) && url.searchParams.get("ticket") === session.ticket;
    },
  },
};

const checkpoints = (env) =>
  String(env.CHECKPOINTS || "linkvertise,lootlabs")
    .split(",")
    .map((name) => name.trim().toLowerCase())
    .filter((name) => providers[name] && providers[name].ready(env));

async function makeKey(env, tier, hours) {
  const key = "CR-" + crypto.randomUUID();
  const record = { tier, expires: Date.now() + hours * 3600000, userId: null };
  await env.KEYS.put("key:" + key, JSON.stringify(record), { expirationTtl: Math.ceil(hours * 3600) + 86400 });
  return { key, record };
}

const countOf = async (env, name) => Number(await env.KEYS.get(name)) || 0;
const bump = async (env, name, seconds) => env.KEYS.put(name, String((await countOf(env, name)) + 1), { expirationTtl: seconds });
const dayName = (request) => "day:" + new Date().toISOString().slice(0, 10) + ":" + ipOf(request);

async function loadSession(request, env) {
  const match = /(?:^|;\s*)cr=([A-Za-z0-9-]{10,64})/.exec(request.headers.get("Cookie") || "");
  if (!match) return null;
  const session = await env.KEYS.get("session:" + match[1], "json");
  return session ? { id: match[1], ...session } : null;
}

const saveSession = (env, { id, ...session }) => env.KEYS.put("session:" + id, JSON.stringify(session), { expirationTtl: 3600 });

async function begin(request, env) {
  const steps = checkpoints(env);
  if (String(env.PUBLIC_KEYS).toLowerCase() === "off") return note("Private", "Keys are given out by the team only.", 403);
  if (!steps.length) return note("Not set up", "No checkpoint is configured yet.", 503);
  if ((await countOf(env, dayName(request))) >= number(env.MAX_PER_DAY, 5)) return note("Daily limit", "You already got enough keys today.", 429);
  const current = await loadSession(request, env);
  if (current && current.step < steps.length) return stepPage(current.step, steps.length);
  const session = { id: crypto.randomUUID(), step: 0, ip: ipOf(request), sent: 0, ticket: null };
  await saveSession(env, session);
  return stepPage(0, steps.length, "cr=" + session.id + "; Path=/; Max-Age=3600; HttpOnly; Secure; SameSite=Lax");
}

async function go(request, url, env) {
  const session = await loadSession(request, env);
  const steps = checkpoints(env);
  if (!session || session.step >= steps.length) return refused();
  session.sent = Date.now();
  session.ticket = crypto.randomUUID();
  await saveSession(env, session);
  const target = await providers[steps[session.step]].start(url, env, session);
  if (!target) return note("Try again", "The link service did not answer. Try again in a minute.", 502);
  return new Response(null, { status: 302, headers: { Location: target, "Cache-Control": "no-store" } });
}

async function done(request, url, env, name) {
  const session = await loadSession(request, env);
  const steps = checkpoints(env);
  if (!session || steps[session.step] !== name || !session.sent) return refused();
  if (Date.now() - session.sent < number(env.MIN_SECONDS, 10) * 1000) return refused();
  if (String(env.STRICT_IP).toLowerCase() === "true" && session.ip !== ipOf(request)) return refused();
  if (!(await providers[name].proved(url, env, session))) return refused();
  session.step += 1;
  session.sent = 0;
  session.ticket = null;
  if (session.step < steps.length) {
    await saveSession(env, session);
    return stepPage(session.step, steps.length);
  }
  await env.KEYS.delete("session:" + session.id);
  await bump(env, dayName(request), 172800);
  const hours = number(env.KEY_HOURS, 24);
  const { key } = await makeKey(env, "Free", hours);
  return keyPage(key, hours);
}

async function check(request, env) {
  const fails = "fail:" + ipOf(request);
  if ((await countOf(env, fails)) >= number(env.MAX_TRIES, 20)) return { status: 429, message: "Too many attempts. Wait ten minutes." };
  const body = await request.json().catch(() => null);
  if (!body || typeof body.key !== "string" || body.key.length > 100 || !Number(body.userId)) return { status: 400, message: "Bad request" };
  const places = String(env.ALLOWED_PLACES || "").split(",").map((id) => id.trim()).filter(Boolean);
  if (places.length && !places.includes(String(body.placeId))) return { message: "This key does not work in this game." };
  if (await env.KEYS.get("ban:" + Number(body.userId))) return { message: "You are banned." };
  const name = "key:" + body.key;
  const record = await env.KEYS.get(name, "json");
  if (!record) {
    await bump(env, fails, 600);
    return { message: "That key does not exist." };
  }
  const left = record.expires - Date.now();
  if (left <= 0) return { message: "That key has expired." };
  if (record.userId && record.userId !== Number(body.userId)) return { message: "That key belongs to another player." };
  if (!record.userId) {
    record.userId = Number(body.userId);
    await env.KEYS.put(name, JSON.stringify(record), { expirationTtl: Math.ceil(left / 1000) + 86400 });
  }
  return { valid: true, record, left };
}

async function verify(request, env) {
  const result = await check(request, env);
  if (!result.valid) return answer({ valid: false, message: result.message }, result.status || 200);
  const script = await env.KEYS.get("script");
  return answer({ valid: true, tier: result.record.tier, hours: result.left / 3600000, script: script || undefined });
}

async function load(request, env) {
  const result = await check(request, env);
  const text = (body, status) => new Response(body, { status, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
  if (!result.valid) return text(result.message, result.status || 403);
  const library = await env.KEYS.get("library");
  return library ? text(library, 200) : text("No library is stored on the server.", 503);
}

async function admin(request, env, fixed) {
  const fails = "fail:" + ipOf(request);
  if ((await countOf(env, fails)) >= number(env.MAX_TRIES, 20)) return answer({ error: "Too many attempts" }, 429);
  if (!env.ADMIN_SECRET || request.headers.get("Authorization") !== "Bearer " + env.ADMIN_SECRET) {
    await bump(env, fails, 600);
    return answer({ error: "Not allowed" }, 401);
  }
  const body = await request.json().catch(() => ({}));
  const action = fixed || body.action;
  if (action === "create") {
    const { key, record } = await makeKey(env, String(body.tier || "Free").slice(0, 20), number(body.hours, 24));
    return answer({ key, ...record });
  }
  if (action === "revoke" && body.key) {
    await env.KEYS.delete("key:" + body.key);
    return answer({ revoked: body.key });
  }
  if (action === "ban" && Number(body.userId)) {
    await env.KEYS.put("ban:" + Number(body.userId), "1");
    return answer({ banned: Number(body.userId) });
  }
  if (action === "unban" && Number(body.userId)) {
    await env.KEYS.delete("ban:" + Number(body.userId));
    return answer({ unbanned: Number(body.userId) });
  }
  if (action === "list") {
    const found = await env.KEYS.list({ prefix: "key:", limit: 50 });
    const keys = await Promise.all(found.keys.map(async ({ name }) => ({ key: name.slice(4), ...(await env.KEYS.get(name, "json")) })));
    return answer({ keys });
  }
  return answer({ error: "Unknown action" }, 400);
}

const panel = () =>
  html(
    "Team panel",
    `<input id="s" type="password" placeholder="Admin secret">
<input id="t" placeholder="Tier, such as VIP"><input id="h" type="number" placeholder="Hours">
<button data-a="create">Create key</button><button data-a="list">List keys</button>
<input id="k" placeholder="Key to revoke"><button data-a="revoke">Revoke key</button>
<input id="u" type="number" placeholder="Roblox user ID"><button data-a="ban">Ban</button><button data-a="unban">Unban</button>
<pre id="o"></pre>
<script>
const v = (id) => document.getElementById(id).value.trim();
document.querySelectorAll("button").forEach((b) => b.onclick = async () => {
  const reply = await fetch("/admin/api", { method: "POST", headers: { "Content-Type": "application/json", Authorization: "Bearer " + v("s") }, body: JSON.stringify({ action: b.dataset.a, tier: v("t"), hours: v("h"), key: v("k"), userId: v("u") }) });
  document.getElementById("o").textContent = JSON.stringify(await reply.json(), null, 2);
});
</script>`
  );

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    try {
      if (request.method === "GET") {
        if (url.pathname === "/get") return await begin(request, env);
        if (url.pathname === "/go") return await go(request, url, env);
        if (url.pathname === "/done/linkvertise") return await done(request, url, env, "linkvertise");
        if (url.pathname === "/done/lootlabs") return await done(request, url, env, "lootlabs");
        if (url.pathname === "/admin") return panel();
      }
      if (request.method === "POST") {
        if (url.pathname === "/verify") return await verify(request, env);
        if (url.pathname === "/load") return await load(request, env);
        if (url.pathname === "/new") return await admin(request, env, "create");
        if (url.pathname === "/admin/api") return await admin(request, env);
      }
      return answer({ error: "Not found" }, 404);
    } catch {
      return answer({ valid: false, message: "Server error. Try again." }, 500);
    }
  },
};
