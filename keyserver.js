const encoder = new TextEncoder();
const LETTERS = "abcdefghijklmnopqrstuvwxyz0123456789";
const SESSION_MINUTES = 30;

const number = (value, fallback) => Number(value) || fallback;
const listOf = (value) => String(value || "").split(",").map((item) => item.trim()).filter(Boolean);
const ipOf = (request) => request.headers.get("CF-Connecting-IP") || "unknown";
const answer = (data, status = 200, headers = {}) => Response.json(data, { status, headers: { "Cache-Control": "no-store", ...headers } });
const refuse = (error, bypass = false, status = 400) => ({ status, data: { error, bypass } });

function randomInt(max) {
  const limit = Math.floor(0x100000000 / max) * max;
  const box = new Uint32Array(1);
  do crypto.getRandomValues(box);
  while (box[0] >= limit);
  return box[0] % max;
}
const chooseOne = (items) => items[randomInt(items.length)];
function shuffle(items) {
  const copy = [...items];
  for (let i = copy.length - 1; i > 0; i--) {
    const j = randomInt(i + 1);
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}
const newKey = () => Array.from({ length: 16 }, () => LETTERS[randomInt(LETTERS.length)]).join("");

const toBase64 = (bytes) => btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const fromBase64 = (text) => Uint8Array.from(atob(text.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
async function sign(env, text) {
  const secret = env.SIGN_SECRET || env.ADMIN_SECRET;
  if (!secret) throw new Error("No secret");
  const key = await crypto.subtle.importKey("raw", encoder.encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  return toBase64(new Uint8Array(await crypto.subtle.sign("HMAC", key, encoder.encode(text))));
}
async function pack(env, data) {
  const body = toBase64(encoder.encode(JSON.stringify(data)));
  return body + "." + (await sign(env, body));
}
async function unpack(env, token) {
  const [body, mac] = String(token || "").split(".");
  if (!body || !mac || mac !== (await sign(env, body))) return null;
  return JSON.parse(new TextDecoder().decode(fromBase64(body)));
}

const discordChecks = (env) => Boolean(env.DISCORD_CLIENT_ID && env.DISCORD_CLIENT_SECRET && env.DISCORD_GUILD_ID);

const TASKS = {
  wait: {
    label: "Wait",
    seconds: (env) => number(env.WAIT_SECONDS, 30),
    make: () => ({ title: "Wait a moment", text: "Keep this page open until the timer ends." }),
  },
  sponsor: {
    label: "Sponsor",
    ready: (env) => env.SPONSOR_LINK,
    seconds: (env) => number(env.SPONSOR_SECONDS, 15),
    make: (env) => ({ title: "Visit our sponsor", text: env.SPONSOR_TEXT || "Open the sponsor, then wait for the timer.", link: env.SPONSOR_LINK, image: env.SPONSOR_IMAGE || "" }),
  },
  discord: {
    label: "Discord",
    ready: (env) => env.DISCORD_INVITE,
    seconds: (env) => (discordChecks(env) ? 0 : 15),
    make: (env) => ({
      title: "Join our Discord",
      text: discordChecks(env) ? "Join the server, then confirm with Discord." : "Open the invite and join, then wait for the timer.",
      link: env.DISCORD_INVITE,
      check: discordChecks(env),
    }),
  },
  hold: {
    label: "Hold",
    seconds: () => 5,
    make: () => ({ title: "Hold the button", text: "Press and hold until the bar is full." }),
  },
  math: {
    label: "Solve",
    seconds: () => 3,
    make: () => {
      const a = randomInt(40) + 10, b = randomInt(8) + 2, c = randomInt(8) + 2;
      return { title: "Solve it", text: `What is ${a} + ${b} × ${c}?`, answer: String(a + b * c) };
    },
  },
  pick: {
    label: "Pick",
    seconds: () => 2,
    make: () => {
      const icons = shuffle([["moon", "🌙"], ["star", "⭐"], ["sun", "☀️"], ["cloud", "☁️"], ["fire", "🔥"], ["heart", "❤️"]]);
      const target = randomInt(icons.length);
      return { title: "Pick the right one", text: `Tap the ${icons[target][0]}.`, options: icons.map((icon) => icon[1]), answer: String(target) };
    },
  },
  order: {
    label: "Order",
    seconds: () => 3,
    make: () => {
      const numbers = shuffle(Array.from({ length: 90 }, (_, i) => i + 10)).slice(0, 5);
      return { title: "Put them in order", text: "Tap the numbers from smallest to largest.", numbers, answer: [...numbers].sort((x, y) => x - y).join(",") };
    },
  },
};

const ready = (env, name) => !TASKS[name].ready || Boolean(TASKS[name].ready(env));
const plan = (env) =>
  shuffle([
    chooseOne(["wait", "sponsor"].filter((name) => ready(env, name))),
    chooseOne(["math", "pick", "order"]),
    ready(env, "discord") ? "discord" : "hold",
  ]);

async function issue(env, session) {
  const name = session.t[session.i];
  const { answer: solution, ...shown } = TASKS[name].make(env);
  const hidden = solution === undefined ? null : await sign(env, session.s + ":" + solution);
  const token = await pack(env, { ...session, at: Date.now(), a: hidden });
  return {
    status: 200,
    data: {
      step: session.i + 1,
      total: session.t.length,
      steps: session.t.map((item) => TASKS[item].label),
      task: { ...shown, type: name, seconds: TASKS[name].seconds(env) },
      token,
    },
  };
}

const countOf = async (env, name) => Number(await env.KEYS.get(name)) || 0;
async function bump(env, name, seconds) {
  try {
    await env.KEYS.put(name, String((await countOf(env, name)) + 1), { expirationTtl: seconds });
  } catch {}
}
const dayName = (request) => "day:" + new Date().toISOString().slice(0, 10) + ":" + ipOf(request);

async function makeKey(env, tier, hours) {
  const key = newKey();
  const record = { tier, expires: Date.now() + hours * 3600000, userId: null };
  await env.KEYS.put("key:" + key, JSON.stringify(record), { expirationTtl: Math.ceil(hours * 3600) + 86400 });
  return { key, record };
}

async function advance(request, env, session) {
  session.i += 1;
  if (session.i < session.t.length) return issue(env, session);
  const day = dayName(request);
  if ((await countOf(env, day)) >= number(env.MAX_PER_DAY, 5)) return refuse("You already got enough keys today.", false, 429);
  await env.KEYS.put("used:" + session.s, "1", { expirationTtl: SESSION_MINUTES * 60 });
  await bump(env, day, 172800);
  const { key, record } = await makeKey(env, "Free", number(env.KEY_HOURS, 24));
  return { status: 200, data: { done: true, key, expires: record.expires } };
}

async function readSession(request, env, token) {
  const session = await unpack(env, token);
  if (!session) return { error: refuse("Bypass detected: this session was changed.", true, 403) };
  if (Date.now() - session.c > SESSION_MINUTES * 60000) return { error: refuse("Your session expired. Start again.", false, 410) };
  if (String(env.STRICT_IP) === "true" && session.ip !== (await sign(env, ipOf(request)))) {
    return { error: refuse("Bypass detected: your connection changed.", true, 403) };
  }
  if (await env.KEYS.get("used:" + session.s)) return { error: refuse("Bypass detected: this session already got its key.", true, 403) };
  return { session };
}

async function start(request, env, body) {
  if (String(env.PUBLIC_KEYS).toLowerCase() === "off") return refuse("Keys are given out by the team only.", false, 403);
  const agent = request.headers.get("User-Agent") || "";
  if (body.bot || !agent || /curl|wget|python|httpclient|axios|node-fetch|go-http|postman|headless/i.test(agent)) {
    return refuse("Bypass detected: automated browsers are not allowed.", true, 403);
  }
  if ((await countOf(env, dayName(request))) >= number(env.MAX_PER_DAY, 5)) return refuse("You already got enough keys today.", false, 429);
  const hour = "starts:" + new Date().toISOString().slice(0, 13) + ":" + ipOf(request);
  if ((await countOf(env, hour)) >= number(env.MAX_STARTS, 20)) return refuse("Too many tries. Come back in an hour.", false, 429);
  await bump(env, hour, 3600);
  return issue(env, { s: crypto.randomUUID(), c: Date.now(), i: 0, t: plan(env), ip: await sign(env, ipOf(request)) });
}

async function submit(request, env, body) {
  const { session, error } = await readSession(request, env, body.token);
  if (error) return error;
  const name = session.t[session.i];
  if (name === "discord" && discordChecks(env)) return refuse("Bypass detected: confirm with the Discord button.", true, 403);
  if (Date.now() - session.at < TASKS[name].seconds(env) * 1000) return refuse("Bypass detected: you finished too fast.", true, 403);
  if (session.a && session.a !== (await sign(env, session.s + ":" + String(body.answer)))) {
    const fails = "fail:" + ipOf(request);
    if ((await countOf(env, fails)) >= number(env.MAX_TRIES, 10)) return refuse("Too many wrong answers. Wait ten minutes.", true, 429);
    await bump(env, fails, 600);
    const again = await issue(env, session);
    again.data.wrong = true;
    return again;
  }
  return advance(request, env, session);
}

async function retry(request, env, body) {
  const { session, error } = await readSession(request, env, body.token);
  return error || issue(env, session);
}

function cors(request, env) {
  const origin = request.headers.get("Origin") || "";
  if (!env.SITE_URL || origin !== new URL(env.SITE_URL).origin) return null;
  return { "Access-Control-Allow-Origin": origin, "Access-Control-Allow-Methods": "POST", "Access-Control-Allow-Headers": "Content-Type", Vary: "Origin" };
}

async function siteApi(request, env, url) {
  const headers = cors(request, env);
  if (!headers) return answer({ error: "Bypass detected: use the official key website.", bypass: true }, 403);
  if (request.method === "OPTIONS") return new Response(null, { status: 204, headers });
  const routes = { "/api/start": start, "/api/submit": submit, "/api/retry": retry };
  const route = routes[url.pathname];
  if (request.method !== "POST" || !route) return answer({ error: "Not found" }, 404, headers);
  const body = await request.json().catch(() => ({}));
  const result = await route(request, env, body || {}).catch(() => refuse("Server error. Try again.", false, 500));
  return answer(result.data, result.status, headers);
}

const backToSite = (env, result) =>
  new Response(null, { status: 302, headers: { Location: env.SITE_URL + "#r=" + toBase64(encoder.encode(JSON.stringify(result.data))), "Cache-Control": "no-store" } });

async function discordStart(request, env, url) {
  const token = url.searchParams.get("token");
  const { session, error } = await readSession(request, env, token);
  if (error) return backToSite(env, error);
  if (!discordChecks(env) || session.t[session.i] !== "discord") return backToSite(env, refuse("Bypass detected: that step is not open.", true));
  const query = new URLSearchParams({ response_type: "code", client_id: env.DISCORD_CLIENT_ID, scope: "identify guilds", state: token, redirect_uri: url.origin + "/discord/callback" });
  return new Response(null, { status: 302, headers: { Location: "https://discord.com/oauth2/authorize?" + query } });
}

async function discordCallback(request, env, url) {
  const { session, error } = await readSession(request, env, url.searchParams.get("state"));
  if (error) return backToSite(env, error);
  if (!discordChecks(env) || session.t[session.i] !== "discord") return backToSite(env, refuse("Bypass detected: that step is not open.", true));
  const exchange = await fetch("https://discord.com/api/oauth2/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ client_id: env.DISCORD_CLIENT_ID, client_secret: env.DISCORD_CLIENT_SECRET, grant_type: "authorization_code", code: url.searchParams.get("code") || "", redirect_uri: url.origin + "/discord/callback" }),
  });
  const access = (await exchange.json()).access_token;
  const guilds = access ? await (await fetch("https://discord.com/api/users/@me/guilds", { headers: { Authorization: "Bearer " + access } })).json() : [];
  if (Array.isArray(guilds) && guilds.some((guild) => guild.id === env.DISCORD_GUILD_ID)) return backToSite(env, await advance(request, env, session));
  const again = await issue(env, session);
  again.data.error = "Join our Discord server first, then confirm again.";
  return backToSite(env, again);
}

async function check(request, env) {
  const fails = "fail:" + ipOf(request);
  if ((await countOf(env, fails)) >= number(env.MAX_TRIES, 10)) return { status: 429, message: "Too many attempts. Wait ten minutes." };
  const body = request.method === "GET" ? Object.fromEntries(new URL(request.url).searchParams) : await request.json().catch(() => null);
  if (!body || typeof body.key !== "string" || body.key.length > 64 || !Number(body.userId)) return { status: 400, message: "Bad request" };
  const places = listOf(env.ALLOWED_PLACES);
  if (places.length && !places.includes(String(body.placeId))) return { message: "This key does not work in this game." };
  if (await env.KEYS.get("ban:" + Number(body.userId))) return { message: "You are banned." };
  const name = "key:" + body.key.trim().toLowerCase();
  const record = await env.KEYS.get(name, "json");
  if (!record) {
    await bump(env, fails, 600);
    return { message: "That key does not exist." };
  }
  const left = record.expires - Date.now();
  if (left <= 0) return { message: "That key has expired. Get a new one." };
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

async function admin(request, env) {
  const fails = "admin:" + ipOf(request);
  if ((await countOf(env, fails)) >= 10) return answer({ error: "Too many attempts" }, 429);
  if (!env.ADMIN_SECRET || request.headers.get("Authorization") !== "Bearer " + env.ADMIN_SECRET) {
    await bump(env, fails, 600);
    return answer({ error: "Not allowed" }, 401);
  }
  const body = await request.json().catch(() => ({}));
  if (body.action === "create") {
    const { key, record } = await makeKey(env, String(body.tier || "Free").slice(0, 20), number(body.hours, 24));
    return answer({ key, ...record });
  }
  if (body.action === "revoke" && body.key) {
    await env.KEYS.delete("key:" + body.key);
    return answer({ revoked: body.key });
  }
  if ((body.action === "ban" || body.action === "unban") && Number(body.userId)) {
    if (body.action === "ban") await env.KEYS.put("ban:" + Number(body.userId), "1");
    else await env.KEYS.delete("ban:" + Number(body.userId));
    return answer({ [body.action]: Number(body.userId) });
  }
  if (body.action === "list") {
    const found = await env.KEYS.list({ prefix: "key:", limit: 50 });
    const keys = await Promise.all(found.keys.map(async ({ name }) => ({ key: name.slice(4), ...(await env.KEYS.get(name, "json")) })));
    return answer({ keys });
  }
  return answer({ error: "Unknown action" }, 400);
}

const PANEL = `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Team panel</title>
<style>body{margin:0;background:#08080a;color:#f4f4f6;font-family:system-ui,sans-serif;display:grid;place-items:center;min-height:100vh}
main{width:min(92vw,440px);padding:24px;border:1px solid #2a2a2e;border-radius:20px}
input,button{box-sizing:border-box;width:100%;margin:5px 0;padding:12px;border-radius:12px;font-size:16px;border:1px solid #2a2a2e;background:#141416;color:#fff}
button{background:#fff;color:#000;font-weight:700}pre{white-space:pre-wrap;word-break:break-all;color:#8a8a92}</style>
<main><h2>Team panel</h2>
<input id="s" type="password" placeholder="Admin secret">
<input id="t" placeholder="Tier, such as VIP"><input id="h" type="number" placeholder="Hours">
<button data-a="create">Create key</button><button data-a="list">List keys</button>
<input id="k" placeholder="Key to revoke"><button data-a="revoke">Revoke key</button>
<input id="u" type="number" placeholder="Roblox user ID"><button data-a="ban">Ban</button><button data-a="unban">Unban</button>
<pre id="o"></pre></main>
<script>
const v = (id) => document.getElementById(id).value.trim();
document.querySelectorAll("button").forEach((b) => b.onclick = async () => {
  const reply = await fetch("/admin/api", { method: "POST", headers: { "Content-Type": "application/json", Authorization: "Bearer " + v("s") }, body: JSON.stringify({ action: b.dataset.a, tier: v("t"), hours: v("h"), key: v("k"), userId: v("u") }) });
  document.getElementById("o").textContent = JSON.stringify(await reply.json(), null, 2);
});
</script>`;

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    try {
      if (url.pathname.startsWith("/api/")) return await siteApi(request, env, url);
      if (request.method === "GET") {
        if (url.pathname === "/verify") return await verify(request, env);
        if (url.pathname === "/discord/start") return await discordStart(request, env, url);
        if (url.pathname === "/discord/callback") return await discordCallback(request, env, url);
        if (url.pathname === "/admin") return new Response(PANEL, { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }
      if (request.method === "POST") {
        if (url.pathname === "/verify") return await verify(request, env);
        if (url.pathname === "/load") return await load(request, env);
        if (url.pathname === "/admin/api") return await admin(request, env);
      }
      return answer({ error: "Not found" }, 404);
    } catch {
      return answer({ valid: false, error: "Server error. Try again.", message: "Server error. Try again." }, 500);
    }
  },
};
