# 🛠️ Start here — install an executor and run the script

Project repo: <https://github.com/MEZTKING/blox-fruits-auto-suite>

A `.lua` file cannot run on its own. Roblox needs an **executor** — a small app
that attaches to the Roblox client and runs Lua for you. This page walks through
the whole thing once, in order.

> Notes: executors are third-party tools. Use an alt account the first time.
> Only download from the official sites below, never from YouTube re-uploads or
> "executor download" ad pages. No legit executor needs your Roblox password —
> they attach locally. Xbox/PlayStation cannot run executors; use PC or mobile.

---

## Step 1 — pick the one for your device

| Device | Use this | Official page |
| --- | --- | --- |
| Windows 10 / 11 | **JJSploit** (free, no key, direct download) | `JJSploit-portable.zip` in this folder |
| Windows, better compatibility | Xeno (free, no key, ad-link download) | <https://www.xeno.now/> |
| Android | **Arceus X** (free, no key) | <https://spdmteam.com/> |
| Android, alternate | Delta (free, key required) | <https://deltaexploits.gg/> |
| iPhone / iPad | **Delta iOS** (key required) | <https://deltaexploits.gg/> |

All are free and Xeno/Arceus X have **no key system at all** — nothing to grind
through before you can script. Solara has no key but hides the download behind
an ad link; Delta is the fallback for iOS and for Android if Arceus misbehaves,
but it does use a key page.

If one of them is temporarily patched after a Roblox update, wait for its update
or check a status board such as <https://roscripts.io/executors> before trying a
random alternative.

---

## Step 2 — install it

### Windows (JJSploit — nothing to unlock)

`JJSploit-portable.zip` is included next to this file, so there is **no
ad link and no key**. It is a portable build mirrored from WeAreDevs.

1. Extract the zip anywhere permanent (e.g. `C:\JJSploit`).
2. Run `JJSploit-portable.exe`. SmartScreen may warn → **More info → Run anyway**.
3. Open **Roblox**, join **Blox Fruits**, and wait until your character is standing in the world.
4. Use JJSploit's **Attach** button, paste the one-liner into its script box and execute.

> SHA-256 of `JJSploit-portable.zip`:
> `bbd235754dddeb645136e166a6d52cdf301bb55a26e3f68f43184258087f9b7f`
> Doubt the mirror? The source is <https://wearedevs.net/d/JJSploit>.

### Windows (alternate: Xeno — no key, but one LootLabs page)

Xeno has better script compatibility. If JJSploit feels limited, download it from
<https://www.xeno.now/>, run it, press **Attach** once Roblox is open and paste the
script. It has **no key**, just a short task page on download.

### Android (Arceus X — no key)

1. Open <https://spdmteam.com/> on the phone and get the Arceus X **Neo** APK.
2. Allow "install unknown apps" for your browser when Android asks.
3. On first launch, grant Arceus the **display-over-other-apps** permission it asks for.
4. Open **Roblox**, log in and join **Blox Fruits**; wait until your character is standing in the game.
5. Tap the Arceus floating icon, press **Attach**, then go back into Blox Fruits.
5. Open Arceus' script editor, paste the one-liner and execute.

### Android (alternate: Delta — key required, only if Arceus fails)

1. Open <https://deltaexploits.gg/> and download the APK.
2. Delta opens its **Key System** first. That text box is **only for the short
   key** from the link it shows — not for the script.
3. Tap **Get Key**, finish the ad page (tap **Free Access**, then **Continue**
   through each page), copy the key it gives you, paste it in the box and press
   check.
4. Open **Blox Fruits**, wait until your character stands in the game, then
   press **Attach / Inject** in Delta.
5. Paste the one-liner into Delta's script editor — only after the key is
   accepted.

### iPhone / iPad (Delta iOS)

Delta's iOS build is sideloaded (AltStore / Sideloadly or the method on their
site). It is the most involved option — if you have a Windows PC or an Android
phone, use those instead. Follow the steps on <https://deltaexploits.gg/>.

---

## Mobile notes (Android / iPhone)

The menu is built for touch: it auto-scales to the screen, slides by dragging the
title bar and every switch/slider is tappable. On a phone there is **no Right
Shift**, so the menu opens by itself on execute — use the **—** button to
minimise it and only use **✕** when you want to unload.

What works differently on mobile:

- **Fast attack works** (it activates the equipped tool), and so do raids/farm.
- **Auto skills (Z/X/C/V) and auto-sail (W)** rely on simulated key presses.
  Most Android executors forward them, but if skills never fire, tap them
  manually or use a fruit whose main attack is enough.
- **Performance:** turn off ESP, chest and fruit collection on weaker phones and
  raise the attack delay to ~0.15–0.2 s.
- **iPhone** needs Delta to be sideloaded (AltStore/Sideloadly + a free Apple
  ID, which has to be re-signed every 7 days). Android is much less hassle
  thanks to keyless Arceus X.

---

## Step 3 — run the script

Copy this **one line** into the executor's script box and press **Execute** while
you are in Blox Fruits:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/MEZTKING/blox-fruits-auto-suite/main/BloxFruitsAuto.lua"))()
```

The menu opens after a couple of seconds. Press **Right Shift** to show/hide it,
**End** to unload.

### If the one-liner fails

- The URL may be blocked by your network or the executor's `HttpGet`. Download
  [`BloxFruitsAuto.lua`](BloxFruitsAuto.lua), open it in a text editor, select
  all, copy, paste the whole thing into the executor and execute.
- The upload is a mirror only — the file in this folder is always the source of
  truth.

---

## Step 4 — actually use it

1. The menu opens on **Farm**.
2. Go to **Settings → Presets** and pick **Auto Farm**.
3. Equip a sword or fruit (fast attack does nothing with empty hands).
4. Enable **Fast Attack** on the **Combat** tab.
5. Press **Auto Farm** and watch it work. Stop with **Settings → Stop All Features**.

For raids, mastery, sea events and V4 follow the "Recommended usage" section in
[`README.md`](README.md).

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| "attempt to call a nil value" on execute | The executor is not attached. Attach/inject first, then execute. |
| Nothing happens at all | Roblox may have updated and broken the executor. Update the executor. |
| One-liner errors on `HttpGet` | Use the copy-paste method from Step 3. |
| Script executes but no menu | Wait 3–5 seconds; if still nothing, re-execute after your character has fully loaded. |
| Mobile: cannot paste | Long-press the executor's code box → Paste. Some keyboards hide the clipboard button — use Gboard's clipboard. |
| Kicked / "exploit detected" | Usually a temporary executor detection; rejoin and try again, or use the other executor. |
| `CommF_ remote not found` notification | You executed before the game loaded. Re-execute once your character is in the world. |

**Does it need a key?** Solara: no. Delta: yes, free, from its own app.

**Can I get banned?** Possible but uncommon. Blox Fruits is not aggressive about
it. Don't run obvious 24/7 farms on your main account for months without breaks.
