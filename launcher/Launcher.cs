using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace BloxFruitsAuto
{
    static class Program
    {
        [STAThread]
        static void Main()
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new LauncherForm());
        }
    }

    class LauncherForm : Form
    {
        const string LOADER = "https://files.catbox.moe/qnkb1c.lua";
        const string MANIFEST = "https://files.catbox.moe/42az7c.json";
        const string REPO = "https://github.com/MEZTKING/blox-fruits-auto-suite";
        const string APP_VERSION = "1.1.0";
        const string SCRIPT_VERSION = "1.4.0";

        Label status;
        Label versionLabel;
        Timer statusTimer;

        public LauncherForm()
        {
            Text = "Blox Fruits Auto Suite";
            ClientSize = new Size(720, 600);
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Color.FromArgb(18, 18, 26);
            ForeColor = Color.FromArgb(235, 235, 245);
            Font = new Font("Segoe UI", 9.5f);
            MaximizeBox = false;
            FormBorderStyle = FormBorderStyle.FixedSingle;

            AddLabel("⚔  Blox Fruits Auto Suite", 22, 16, 16f, FontStyle.Bold, Color.White);
            AddLabel("Launcher " + APP_VERSION + " · copies the script, extracts the executor, checks for updates.",
                24, 54, 9f, FontStyle.Regular, Color.FromArgb(160, 160, 180));

            versionLabel = AddLabel("Checking latest version…", 24, 78, 9f, FontStyle.Bold, Color.FromArgb(160, 160, 180));

            AddGroup("1 · Copy the script", 20, 106, 680, 112);
            AddButton("Copy script to clipboard", 36, 138, 300, 34, Color.FromArgb(124, 92, 255), Color.White, CopyScript);
            AddButton("Copy one-line loader", 348, 138, 300, 34, Color.FromArgb(46, 46, 66), Color.White, CopyLoader);
            AddLabel("Paste it into the executor's script box. One-liner is enough — the script self-updates.",
                36, 180, 8.7f, FontStyle.Regular, Color.FromArgb(150, 150, 170));

            AddGroup("2 · Windows executor", 20, 232, 680, 112);
            AddButton("Extract bundled JJSploit", 36, 264, 300, 34, Color.FromArgb(185, 238, 106), Color.FromArgb(20, 20, 20), ExtractExecutor);
            AddButton("Open executor folder", 348, 264, 300, 34, Color.FromArgb(46, 46, 66), Color.White, OpenExecutorFolder);
            AddLabel("JJSploit is inside this exe. No key, no download page. SmartScreen: More info → Run anyway.",
                36, 306, 8.7f, FontStyle.Regular, Color.FromArgb(150, 150, 170));

            AddGroup("3 · Start", 20, 358, 680, 112);
            AddButton("Open Blox Fruits", 36, 390, 300, 34, Color.FromArgb(46, 46, 66), Color.White, OpenGame);
            AddButton("Setup guide", 348, 390, 300, 34, Color.FromArgb(46, 46, 66), Color.White, OpenSetup);
            AddLabel("Join the game first, wait for your character, then attach the executor and paste.",
                36, 432, 8.7f, FontStyle.Regular, Color.FromArgb(150, 150, 170));

            AddButton("GitHub", 20, 492, 160, 30, Color.FromArgb(30, 30, 44), Color.White, OpenRepo);
            AddButton("Report a bug", 190, 492, 160, 30, Color.FromArgb(30, 30, 44), Color.White, OpenIssues);
            AddButton("Check for updates", 360, 492, 180, 30, Color.FromArgb(30, 30, 44), Color.White, CheckVersion);

            status = AddLabel("", 20, 540, 9f, FontStyle.Bold, Color.FromArgb(160, 160, 180));
            status.AutoSize = false;
            status.Size = new Size(680, 40);

            AddLabel("Not affiliated with Gamer Robot Inc. Use an alt account the first time.",
                20, 574, 8f, FontStyle.Regular, Color.FromArgb(110, 110, 130));

            statusTimer = new Timer();
            statusTimer.Interval = 5000;
            statusTimer.Tick += (s, e) => { statusTimer.Stop(); SetStatus(""); };
            Shown += async (s, e) => { StoreScript(); await CheckLatest(); };
        }

        Label AddLabel(string text, int x, int y, float size, FontStyle style, Color color)
        {
            var l = new Label();
            l.Text = text;
            l.Location = new Point(x, y);
            l.AutoSize = true;
            l.Font = new Font("Segoe UI", size, style);
            l.ForeColor = color;
            Controls.Add(l);
            return l;
        }

        void AddGroup(string text, int x, int y, int w, int h)
        {
            var g = new GroupBox();
            g.Text = "  " + text;
            g.Location = new Point(x, y);
            g.Size = new Size(w, h);
            g.ForeColor = Color.FromArgb(150, 140, 210);
            g.BackColor = Color.FromArgb(24, 24, 36);
            Controls.Add(g);
        }

        void AddButton(string text, int x, int y, int w, int h, Color back, Color fore, Action click)
        {
            var b = new Button();
            b.Text = text;
            b.Location = new Point(x, y);
            b.Size = new Size(w, h);
            b.FlatStyle = FlatStyle.Flat;
            b.FlatAppearance.BorderSize = 0;
            b.BackColor = back;
            b.ForeColor = fore;
            b.Font = new Font("Segoe UI", 9.5f, FontStyle.Bold);
            b.Cursor = Cursors.Hand;
            b.Click += (s, e) => { try { click(); } catch (Exception ex) { SetStatus("Error: " + ex.Message, true); } };
            Controls.Add(b);
            b.BringToFront();
        }

        void SetStatus(string text, bool error = false)
        {
            status.Text = text;
            status.ForeColor = error ? Color.FromArgb(240, 110, 120) : Color.FromArgb(185, 238, 106);
            statusTimer.Stop();
            statusTimer.Start();
        }

        string ScriptPath()
        {
            return Path.Combine(ExecutorDir(), "script.lua");
        }

        void StoreScript()
        {
            try
            {
                using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("script.lua"))
                {
                    if (stream == null) return;
                    using (var file = File.Create(ScriptPath())) stream.CopyTo(file);
                }
            }
            catch { }
        }

        void CopyScript()
        {
            var path = ScriptPath();
            if (!File.Exists(path)) StoreScript();
            if (!File.Exists(path)) { SetStatus("Local script missing — re-download the launcher.", true); return; }
            var body = File.ReadAllText(path);
            Clipboard.SetText(body);
            SetStatus("Local script copied (" + body.Length / 1024 + " KB). Paste it into the executor.");
        }

        void CopyLoader()
        {
            Clipboard.SetText("loadstring(game:HttpGet(\"" + LOADER + "\"))()");
            SetStatus("One-liner copied. Paste it into the executor and execute.");
        }

        string ExecutorDir()
        {
            var dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "BloxFruitsAutoSuite");
            Directory.CreateDirectory(dir);
            return dir;
        }

        void ExtractExecutor()
        {
            var dir = ExecutorDir();
            var zipPath = Path.Combine(dir, "JJSploit-portable.zip");
            using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("JJSploit.zip"))
            {
                if (stream == null) { SetStatus("Bundled executor missing from this build.", true); return; }
                using (var file = File.Create(zipPath)) stream.CopyTo(file);
            }
            var outDir = Path.Combine(dir, "executor");
            if (Directory.Exists(outDir)) Directory.Delete(outDir, true);
            ZipFile.ExtractToDirectory(zipPath, outDir);
            var exe = Path.Combine(outDir, "JJSploit-portable.exe");
            SetStatus("Extracted to " + outDir);
            Process.Start("explorer.exe", "/select,\"" + exe + "\"");
        }

        void OpenExecutorFolder()
        {
            var dir = Path.Combine(ExecutorDir(), "executor");
            if (!Directory.Exists(dir)) { SetStatus("Extract the executor first.", true); return; }
            Process.Start("explorer.exe", dir);
        }

        void OpenGame()
        {
            Process.Start(new ProcessStartInfo("roblox://placeId=2753915549") { UseShellExecute = true });
            SetStatus("If Roblox did not open, join Blox Fruits from the website.");
        }

        void OpenSetup() { OpenUrl(REPO + "#quick-start"); }
        void OpenRepo() { OpenUrl(REPO); }
        void OpenIssues() { OpenUrl(REPO + "/issues/new?template=bug_report.yml"); }

        void OpenUrl(string url)
        {
            Process.Start(new ProcessStartInfo(url) { UseShellExecute = true });
        }

        async Task<string> Fetch(string url)
        {
            try
            {
                using (var wc = new WebClient())
                {
                    wc.Headers.Add("User-Agent", "BloxFruitsAutoLauncher/" + APP_VERSION);
                    return await wc.DownloadStringTaskAsync(url + "?u=" + DateTimeOffset.UtcNow.ToUnixTimeSeconds());
                }
            }
            catch { return null; }
        }

        async Task CheckLatest()
        {
            var json = await Fetch(MANIFEST);
            if (json == null)
            {
                versionLabel.Text = "Offline — could not check GitHub.";
                versionLabel.ForeColor = Color.FromArgb(150, 150, 170);
                return;
            }
            var m = Regex.Match(json, "\"version\"\\s*:\\s*\"([0-9.]+)\"");
            if (!m.Success) return;
            versionLabel.Text = "Latest: v" + m.Groups[1].Value + "  ·  installed v" + SCRIPT_VERSION + "  ·  launcher " + APP_VERSION;
            versionLabel.ForeColor = Color.FromArgb(185, 238, 106);
        }

        async void CheckVersion()
        {
            SetStatus("Checking…");
            await CheckLatest();
            var latest = Regex.Match(versionLabel.Text, "v([0-9.]+)");
            if (latest.Success) SetStatus("Latest is v" + latest.Groups[1].Value + ". The script updates itself on launch.");
        }
    }
}
