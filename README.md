# ⚔️ Blox Fruits Auto Suite

**Repo:** <https://github.com/MEZTKING/blox-fruits-auto-suite> · **Release:** <https://github.com/MEZTKING/blox-fruits-auto-suite/releases/latest>

A single-file Blox Fruits automation hub for mobile and PC executors: auto farm,
fast attack, auto raid, fruit mastery, sea events and Race V4 helpers — with a
draggable, mobile-scaled UI, keyboard shortcuts, config saving and ESP.

> **Executor required.** This is a client-side Lua script. Use a trusted Roblox
> executor (JJSploit on Windows, Arceus X on Android). The script itself needs no
> key and no external UI library — the whole hub is one file.

---

## Quick start

1. Windows: run `BloxFruitsAuto-Launcher.exe` and press **Copy script**. Android/iPhone: install Arceus X / Delta — see [`SETUP.md`](SETUP.md).
2. Join **Blox Fruits**, wait until your character has loaded, then paste this into the executor:

   ```lua
   loadstring(game:HttpGet("https://raw.githubusercontent.com/MEZTKING/blox-fruits-auto-suite/main/BloxFruitsAuto.lua"))()
   ```

   Or paste the contents of [`BloxFruitsAuto.lua`](BloxFruitsAuto.lua) directly.
3. Press **Right Shift** to show/hide the menu. **End** unloads the script.
4. Pick a preset in **Settings → Presets**, or enable features manually.
   **Settings → Stop All Features** halts everything at once.

The menu opens on the **Farm** tab. Toggles save themselves to
`BF_AutoSuite_Config.json` when the executor supports `writefile`.

---

## Bot accounts

Need alts to sweep a server? [`bot/`](bot/README.md) has a Playwright account maker plus a **Loot Bot Mode** and **Join Server By ID** flow in Settings → Bot / Multi-account. See [`bot/README.md`](bot/README.md).

## Features

| Tab | What it does |
| --- | --- |
| **Farm** | Auto quest accept/turn-in, auto accept reward, selected-mob farming, "everything nearby", bring-mob, teleports to targets. Chests/fruits are on the same tab but work independently of Auto Farm. |
| **Combat** | Fast attack, adjustable delay, auto skills Z/X/C/V, auto Haki/Ken, auto weapon equip, auto retreat at low HP, auto respawn and return. |
| **Raid** | Auto buy chip, auto start raid, teleport to the raid NPC, auto chest/reward pickup, fast attack inside raids. |
| **Mastery** | Equips a chosen fruit, spams its attacks/skills at nearby enemies, optional farm assist. |
| **Sea Events** | Detects Terrorshark / Sea Beast / Leviathan and similar, unseats you, teleports onto the target and fights; auto-deploys a boat and cruises when idle. |
| **Race V4** | Teleports to the Temple of Time, triggers nearby trial prompts, hunts trial mobs, attempts awakening, auto-fires the V4 ability. |
| **Settings** | Enemy / chest / fruit ESP, notifications, anti-AFK, hop-on-death, presets, save/load/reset config, unload. |

### Updates

The script checks `version.json` on GitHub three seconds after launch and self-updates when a newer version exists. Toggle it in **Settings → Updates**; **Check For Updates Now** forces a check.

### Presets

- **Auto Farm** — farm, fast attack, skills, quests, chests, fruits.
- **Raid** — raid loop, fast attack, skills, chests, chip purchase.
- **Mastery + Sea** — fruit mastery, sea events, boat, fast attack.

---

## Recommended usage

**Auto farm**

1. Enable **Fast Attack** (Combat tab) and equip a melee weapon.
2. Enable **Auto Farm** (Farm tab). Keep **Farm Mode = Auto Quest** for leveling,
   or pick a specific mob / "Everything Nearby".
3. Leave **Auto Chests/Fruits** on if you want the extra income.

**Auto raid (fast attack)**

1. Stand at the raid NPC once, or use **Teleport To Raid NPC**.
2. Choose a chip, enable **Auto Buy Chip**, **Auto Raid** and **Fast Attack**.
3. The script buys the chip, starts the raid, clears enemies and loots.

**Fruit mastery at sea**

1. Put the fruit in your Backpack, pick it on the Mastery tab.
2. Enable **Auto Fruit Mastery** + **Farm Enemies While Mastering**.
3. Add **Fast Attack** and **Auto Skills** so the fruit actually fires.
4. For sea beasts, enable **Auto Sea Event** too (Third Sea).

**Race V4**

1. Awaken your race normally first.
2. Use **Teleport To Temple Of Time**; if the default position is off, stand in
   the Temple and press **Set Temple Position To My Position**.
3. Enable **Auto Ancient Trial** to farm trial mobs, then **Auto Awaken V4**.

---

## Hotkeys

| Key | Action |
| --- | --- |
| `Right Shift` | Show / hide menu |
| `End` | Unload script |

---

## Limitations / notes

- **Fast attack needs an equipped tool.** Empty hands do nothing.
- Quest names and levels in `QUEST_DB` are **best-effort**. When a quest fails to
  start it is blacklisted for the session and the next one is tried.
- **Raid NPC / Temple coordinates are guesses.** Use the save-position buttons
  when they are off.
- Remote names target the live `ReplicatedStorage.Remotes.CommF_` /
  `CommE` API (`CheckQuest`, `StartQuest`, `Reward`, `Raids`, `RaceV4`,
  `Attack`). If an update changes them, edit the `invoke(...)` calls.
- Teleporting can trip anti-cheat on some accounts; the script is intentionally
  conservative with attack delays.
- `writefile` / `isfile` are optional — without them presets still work, only
  config persistence is disabled.
- `fireproximityprompt` is used when available, otherwise ProximityPrompt
  `InputHoldBegin` is called directly.

---

## Project layout

```
BloxFruitsAuto.lua   built single-file script (paste this)
src/01_core.lua      services, config, utilities, notifications, persistence
src/02_ui.lua        custom UI framework, toasts, drag/minimize/keybinds
src/03_modules.lua   game data and Farm/Combat/Raid/Mastery/Sea/V4/ESP logic
src/04_ui_pages.lua  tab contents, status loop, main loops, boot
test/                Lua 5.4 + Roblox mock smoke tests
build.sh             concatenates src/*.lua into the single file
```

Build and test locally:

```sh
npm install          # luaparse syntax check only
sh build.sh
npm test             # needs lua5.4
SCENARIO=raid lua5.4 test/scenario.lua
```

`test/run.lua` loads the whole hub against a mocked Roblox DataModel, toggles
every feature, runs ~50 simulated seconds and unloads; `test/scenario.lua`
asserts individual features (farm, attack, sea, raid, temple, mastery).

---

## Disclaimer

For personal use. Blox Fruits belongs to Gamer Robot Inc. This script is not
affiliated with them. Use at your own risk — no guarantee of zero bans.
