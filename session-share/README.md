# Sharing this session

This folder is a frozen copy of the build session behind the Blox Fruits hub.

## Read it without DSH

Open `transcript.html` in any browser. It contains the conversation and a list of
tool calls (without outputs) — enough for a bug report or review.

## Open it in DSH

You need DSH `0.2.2-rc.5` or compatible:

1. Copy this whole `session-share` folder somewhere.
2. `cd` into the workspace you want the session to appear under (it must exist).
3. Run `node import.js`.
4. Restart DSH and open the session from that workspace's session list.

## Send feedback

Use the issue form: <https://github.com/MEZTKING/blox-fruits-auto-suite/issues/new?template=bug_report.yml>

Include the version (menu title shows it), executor name, what you tapped, and
the console error. The transcript link is public, so a short description plus
the version is enough.
