# Bot account maker

Creates Roblox accounts in a real browser and saves them to `accounts.csv`.
You solve the captcha once per account; everything else is filled automatically
(username, password, birthday).

## Setup

- Node.js 18+
- `npm install` (installs Playwright)
- `npx playwright install chromium`

## Run

```sh
node account-maker.js --count 3 --prefix bf
```

- A browser opens on the Roblox signup page.
- If a captcha appears, solve it in that window.
- On success the account is appended to `accounts.csv` (`username,password,userid,created`).
- Failed attempts are logged and skipped.

Flags: `--count N`, `--prefix text`, `--out file.csv`, `--headless`.

## Using the bots

1. Log into the bot account in Roblox (email-verify it if you want trading).
2. Load the hub script and enable **Settings → Bot / Multi-account → Loot Bot Mode**.
   It sweeps fruits/chests across the whole server and hops when nothing spawns.
3. On your main: **Copy This Server ID**, then paste it into the bot's Join box and
   press **Join Server By ID** so the bot lands in your server.

## Notes

- Roblox limits how many accounts one IP can create per day; if the signup form
  starts failing, wait or use mobile data.
- Email verification is required for trading and helps avoid the "suspicious
  account" checks. Add it manually per account.
- Passwords are random 16-character strings; keep `accounts.csv` private.
