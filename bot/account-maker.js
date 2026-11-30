#!/usr/bin/env node
/**
 * Roblox account maker for Blox Fruits bot accounts.
 * Opens a real browser, fills the signup form, lets you solve the captcha
 * once per account, then saves username/password/UserID to accounts.csv.
 *
 *   npm install
 *   npx playwright install chromium
 *   node account-maker.js --count 5 --prefix bf
 *
 * Options:
 *   --count N      how many accounts (default 3)
 *   --prefix TEXT  username prefix (default "bf")
 *   --out FILE     csv path (default accounts.csv)
 *   --visible      always show the browser (default: shown)
 */
let chromium;
try {
  ({ chromium } = require("playwright"));
} catch {
  ({ chromium } = require("playwright-core"));
}
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

const args = process.argv.slice(2);
function arg(name, fallback) {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
}
const COUNT = Math.max(1, parseInt(arg("count", "3"), 10) || 3);
const PREFIX = (arg("prefix", "bf") || "bf").replace(/[^a-zA-Z0-9_]/g, "").slice(0, 8);
const OUT = path.resolve(arg("out", "accounts.csv"));
const HEADLESS = args.includes("--headless");
const AUTO_HOLD = args.includes("--auto-hold");

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function password() {
  const alphabet = "abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789";
  const special = "!@#$%&*";
  let s = "";
  for (let i = 0; i < 14; i++) s += alphabet[crypto.randomInt(alphabet.length)];
  s += special[crypto.randomInt(special.length)];
  s += crypto.randomInt(10);
  return s;
}

function randomName() {
  const letters = "abcdefghijklmnopqrstuvwxyz";
  let tail = "";
  for (let i = 0; i < 8; i++) tail += letters[crypto.randomInt(letters.length)];
  return (PREFIX + tail).slice(0, 20);
}

async function usernameFree(name) {
  const url = `https://auth.roblox.com/v1/usernames/validate?request.username=${encodeURIComponent(name)}&request.birthday=2000-01-01`;
  try {
    const res = await fetch(url, { headers: { "User-Agent": "Mozilla/5.0" } });
    const body = await res.json();
    return body.code === 0;
  } catch {
    return true;
  }
}

async function createAccount(browser, index) {
  let username = "";
  for (let i = 0; i < 8; i++) {
    const candidate = randomName();
    if (await usernameFree(candidate)) {
      username = candidate;
      break;
    }
    await sleep(400);
  }
  if (!username) throw new Error("could not find a free username");

  const pass = password();
  const context = await browser.newContext({
    viewport: { width: 1100, height: 820 },
    userAgent:
      "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36",
  });
  const page = await context.newPage();

  try {
    await page.goto("https://www.roblox.com/signup", { waitUntil: "domcontentloaded", timeout: 60000 });
    await page.waitForSelector("input[name=signupUsername]", { timeout: 30000 });
    for (let i = 0; i < 2; i++) {
      await page.locator('#onetrust-accept-btn-handler, button:has-text("Accept All"), button:has-text("Accept")').first().click({ timeout: 2500 }).catch(() => {});
      await sleep(500);
    }

    await page.selectOption("select[name=birthdayMonth]", { index: 1 + crypto.randomInt(12) });
    await page.selectOption("select[name=birthdayDay]", { index: 1 + crypto.randomInt(28) });
    await page.selectOption("select[name=birthdayYear]", { value: String(1995 + crypto.randomInt(12)) });

    await page.fill("input[name=signupUsername]", username);
    await page.fill("input[name=signupPassword]", pass);
    await page.locator("#onetrust-accept-btn-handler").click({ timeout: 1500 }).catch(() => {});
    await page.locator("button[name=signupSubmit]").click({ timeout: 15000 });

    console.log(`[${index}] submitted ${username} — solve the captcha in the browser if it appears`);

    const deadline = Date.now() + 240000;
    let ok = false;
    let userId = "";
    let heldFor = 0;
    while (Date.now() < deadline) {
      await sleep(1500);
      const url = page.url();
      const text = await page.locator("body").innerText().catch(() => "");

      // Signed-in check (works even when the URL stays on /).
      const authed = await page.evaluate(async () => {
        try {
          const r = await fetch("https://users.roblox.com/v1/users/authenticated", { credentials: "include" });
          return r.ok ? await r.json() : null;
        } catch {
          return null;
        }
      }).catch(() => null);
      if (authed && authed.id) {
        userId = String(authed.id);
        ok = true;
        break;
      }

      // Roblox "press and hold" human check.
      if (/hold the button/i.test(text) && Date.now() - heldFor > 8000) {
        heldFor = Date.now();
        if (!AUTO_HOLD) {
          console.log(`[${index}] human check on screen - hold the button in the browser`);
          continue;
        }
        heldFor = Date.now();
        const btn = page.getByText(/press and hold/i).first();
        const box = await btn.boundingBox({ timeout: 3000 }).catch(() => null);
        const vp = page.viewportSize() || { width: 1100, height: 900 };
        const x = box ? box.x + box.width / 2 : vp.width / 2;
        const y = box ? box.y + box.height / 2 : vp.height * 0.76;
        await page.mouse.move(x, y);
        await page.mouse.down();
        await sleep(5000);
        await page.mouse.up();
        await sleep(2500);
        await page.locator("button[name=signupSubmit]").click({ timeout: 10000 }).catch(() => {});
        await sleep(3000);
        if (!/hold the button/i.test(await page.locator("body").innerText().catch(() => ""))) {
          await page.locator("button[name=signupSubmit]").click({ timeout: 10000 }).catch(() => {});
        }
      }
      if (/\/home|\/discover|\/charts/.test(url) && !/\/signup/.test(url)) {
        ok = true;
        break;
      }
      if (/thanks for signing up|welcome to roblox/i.test(text)) {
        ok = true;
        break;
      }
      const err = await page.locator(".form-error, .error-message, [class*=errorMessage]").first().innerText().catch(() => "");
      if (err && /taken|invalid|too short|already/i.test(err)) {
        throw new Error(err.trim().slice(0, 120));
      }
    }
    if (!ok) throw new Error("timed out waiting for signup");

    const who = await page.evaluate(async () => {
      try {
        const r = await fetch("https://users.roblox.com/v1/users/authenticated", { credentials: "include" });
        return await r.json();
      } catch {
        return null;
      }
    });
    if (who && who.id) userId = String(who.id);

    const line = [username, pass, userId, new Date().toISOString()].join(",");
    if (!fs.existsSync(OUT)) fs.writeFileSync(OUT, "username,password,userid,created\n");
    fs.appendFileSync(OUT, line + "\n");
    console.log(`[${index}] OK ${username}${userId ? " (id " + userId + ")" : ""}`);
  } catch (e) {
    const shot = `fail-${username}.png`;
    await page.screenshot({ path: shot, fullPage: false }).catch(() => {});
    console.log(`[${index}] FAIL ${username}: ${e.message} (screenshot: ${shot})`);
  } finally {
    await context.close().catch(() => {});
  }
}

(async () => {
  const browser = await chromium.launch({ headless: HEADLESS });
  console.log(`creating ${COUNT} account(s) with prefix "${PREFIX}" -> ${OUT}`);
  for (let i = 1; i <= COUNT; i++) {
    await createAccount(browser, i);
    if (i < COUNT) await sleep(2500);
  }
  await browser.close();
  console.log("done:", OUT);
})();
