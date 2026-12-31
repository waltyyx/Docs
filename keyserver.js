const answer = (data, status = 200) => Response.json(data, { status });

const page = (title, message, key, status = 200) =>
  new Response(
    `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title}</title>
<style>
body{margin:0;min-height:100vh;display:grid;place-items:center;background:#08080a;color:#f4f4f6;font-family:system-ui,sans-serif;text-align:center}
main{width:min(90vw,420px);padding:28px;border:1px solid #2a2a2e;border-radius:20px}
code{display:block;margin:18px 0;padding:14px;background:#141416;border-radius:12px;word-break:break-all;user-select:all}
button{width:100%;padding:14px;border:0;border-radius:12px;background:#fff;color:#000;font-size:16px;font-weight:700}
p{color:#8a8a92}
</style>
<main><h2>${title}</h2><p>${message}</p>${
      key
        ? `<code id="k">${key}</code><button onclick="navigator.clipboard.writeText(document.getElementById('k').textContent).then(()=>this.textContent='Copied')">Copy key</button>`
        : ""
    }</main>`,
    {
      status,
      headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store", "Referrer-Policy": "no-referrer" },
    }
  );

const refused = () => page("Link not accepted", "Go back and use the Get key button again.", null, 403);

async function makeKey(env, tier, hours) {
  const key = "CR-" + crypto.randomUUID();
  const record = { tier, expires: Date.now() + hours * 3600000, userId: null };
  await env.KEYS.put("key:" + key, JSON.stringify(record), { expirationTtl: Math.ceil(hours * 3600) + 86400 });
  return { key, record };
}

async function issuePage(env) {
  const hours = Number(env.KEY_HOURS) || 24;
  const { key } = await makeKey(env, "Free", hours);
  return page("Your key", `Copy it now. It works for ${hours} hours.`, key);
}

async function fromLinkvertise(url, env) {
  const hash = url.searchParams.get("hash") || "";
  if (!env.LINKVERTISE_TOKEN || !/^[A-Za-z0-9]{32,128}$/.test(hash)) return refused();
  const check = "https://publisher.linkvertise.com/api/v1/anti_bypassing?token=" + encodeURIComponent(env.LINKVERTISE_TOKEN) + "&hash=" + hash;
  const reply = await fetch(check, { method: "POST" });
  if (!reply.ok || !/\btrue\b/i.test(await reply.text())) return refused();
  return issuePage(env);
}

async function startLootlabs(url, env) {
  if (!env.LOOTLABS_TOKEN || !env.LOOTLABS_LINK) return page("Not set up", "LootLabs is not configured yet.", null, 503);
  const ticket = crypto.randomUUID();
  await env.KEYS.put("ticket:" + ticket, JSON.stringify({ at: Date.now() }), { expirationTtl: 3600 });
  const reply = await fetch("https://creators.lootlabs.gg/api/public/url_encryptor", {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: "Bearer " + env.LOOTLABS_TOKEN },
    body: JSON.stringify({ destination_url: url.origin + "/done/lootlabs?ticket=" + ticket, api_token: env.LOOTLABS_TOKEN }),
  });
  const data = await reply.json().catch(() => null);
  if (!data || data.type === "error" || typeof data.message !== "string") {
    return page("Try again", "LootLabs did not answer. Try again in a minute.", null, 502);
  }
  const joiner = env.LOOTLABS_LINK.includes("?") ? "&" : "?";
  return new Response(null, { status: 302, headers: { Location: env.LOOTLABS_LINK + joiner + "data=" + data.message, "Cache-Control": "no-store" } });
}

async function finishLootlabs(url, env) {
  const name = "ticket:" + (url.searchParams.get("ticket") || "");
  const ticket = await env.KEYS.get(name, "json");
  if (!ticket || Date.now() - ticket.at < (Number(env.MIN_SECONDS) || 10) * 1000) return refused();
  await env.KEYS.delete(name);
  return issuePage(env);
}

async function createKey(request, env) {
  if (!env.ADMIN_SECRET || request.headers.get("Authorization") !== `Bearer ${env.ADMIN_SECRET}`) {
    return answer({ error: "Not allowed" }, 401);
  }
  const body = await request.json().catch(() => ({}));
  const { key, record } = await makeKey(env, body.tier || "Free", Number(body.hours) || 24);
  return answer({ key, ...record });
}

async function verifyKey(request, env) {
  const body = await request.json().catch(() => null);
  if (!body || typeof body.key !== "string" || body.key.length > 100 || !Number(body.userId)) {
    return answer({ valid: false, message: "Bad request" }, 400);
  }
  const record = await env.KEYS.get("key:" + body.key, "json");
  if (!record) return answer({ valid: false, message: "That key does not exist." });
  const left = record.expires - Date.now();
  if (left <= 0) return answer({ valid: false, message: "That key has expired." });
  if (record.userId && record.userId !== Number(body.userId)) {
    return answer({ valid: false, message: "That key belongs to another player." });
  }
  if (!record.userId) {
    record.userId = Number(body.userId);
    await env.KEYS.put("key:" + body.key, JSON.stringify(record), { expirationTtl: Math.ceil(left / 1000) + 86400 });
  }
  const script = await env.KEYS.get("script");
  return answer({ valid: true, tier: record.tier, hours: left / 3600000, script: script || undefined });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    try {
      if (request.method === "GET") {
        if (url.pathname === "/get/linkvertise") return await fromLinkvertise(url, env);
        if (url.pathname === "/get/lootlabs") return await startLootlabs(url, env);
        if (url.pathname === "/done/lootlabs") return await finishLootlabs(url, env);
      }
      if (request.method === "POST") {
        if (url.pathname === "/new") return await createKey(request, env);
        if (url.pathname === "/verify") return await verifyKey(request, env);
      }
      return answer({ error: "Not found" }, 404);
    } catch {
      return answer({ valid: false, message: "Server error. Try again." }, 500);
    }
  },
};
