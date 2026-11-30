#!/usr/bin/env node
// Import a shared DSH session into this machine's DSH profile.
// Usage: node import.js
// The session then shows up in the DSH Web UI under the current workspace.
const fs = require("fs");
const os = require("os");
const path = require("path");

const root = path.join(os.homedir(), ".dsh", "sessions");
const cwd = process.cwd();
const slug = cwd.replace(/^\/+/, "").replace(/[\\/]/g, "-").replace(/ /g, "~0020");
const dirName = `--${slug}--`;
const id = "session-87ff6424-a30f-4661-8a14-5aa417b3d03c";
const target = path.join(root, dirName, id);

fs.mkdirSync(target, { recursive: true });
const src = path.join(__dirname, "session.v4.jsonl.zstd");
fs.copyFileSync(src, path.join(target, "session.v4.jsonl.zstd"));
fs.writeFileSync(path.join(target, "session.lock"), "");
console.log("imported into", target);
console.log("restart DSH (or reload the Web UI) and open the session from the workspace list.");
