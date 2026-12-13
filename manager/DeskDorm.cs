using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: System.Reflection.AssemblyTitle("DeskDorm")]
[assembly: System.Reflection.AssemblyProduct("DeskDorm")]
[assembly: System.Reflection.AssemblyDescription("Desktop pet manager")]
[assembly: System.Reflection.AssemblyVersion("1.0.0.0")]
[assembly: System.Reflection.AssemblyFileVersion("1.0.0.0")]

namespace DeskDorm
{
    class Pet
    {
        public string Name = "", Role = "", Dir = "", Id = "", DataDir = "";
        public string DirKey = "";
        public Color Tint = Color.Gray;
        public int Port;
        public Image Avatar, AvatarOff, AvatarSmall;
        public List<int> Pids = new List<int>();
        public bool WantOn = true;
        public string Busy = "";
        public DateTime BusySince;
        public bool SentClose;
        public string PanelMsg = "";
        public bool CloseWhenUp;
        public Dictionary<int, DateTime> ClosePids = new Dictionary<int, DateTime>();
        public bool PanelBoot;
        public DateTime GoneAt = DateTime.MinValue;
        public bool Stay;
        public string Note = "";
        public bool Running { get { return Pids.Count > 0; } }
    }

    class ScanResult
    {
        public Dictionary<string, List<int>> Pids = new Dictionary<string, List<int>>();
        public Dictionary<string, bool> Stay = new Dictionary<string, bool>();
    }

    [ComImport, Guid("56FDF342-FD6D-11d0-958A-006097C9A090"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface ITaskbarList
    {
        void HrInit();
        void AddTab(IntPtr hwnd);
        void DeleteTab(IntPtr hwnd);
        void ActivateTab(IntPtr hwnd);
        void SetActiveAlt(IntPtr hwnd);
    }

    [ComImport, Guid("56FDF344-FD6D-11d0-958A-006097C9A090")]
    class TaskbarList { }

    static class Native
    {
        public delegate bool EnumProc(IntPtr h, IntPtr l);
        [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr l);
        [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
        [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
        [DllImport("user32.dll")] public static extern IntPtr GetWindow(IntPtr h, uint cmd);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int InternalGetWindowText(IntPtr h, StringBuilder s, int n);
        [DllImport("user32.dll", EntryPoint = "GetWindowLongPtrW")] public static extern IntPtr GetWindowLongPtr(IntPtr h, int i);
        [DllImport("user32.dll", EntryPoint = "SetWindowLongPtrW")] public static extern IntPtr SetWindowLongPtr(IntPtr h, int i, IntPtr v);
        [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
        [DllImport("user32.dll")] public static extern IntPtr GetTopWindow(IntPtr h);
        [DllImport("user32.dll")] public static extern bool RegisterShellHookWindow(IntPtr h);
        [DllImport("user32.dll")] public static extern bool DeregisterShellHookWindow(IntPtr h);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern uint RegisterWindowMessage(string s);
        [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
        [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
        [DllImport("ntdll.dll")] public static extern int NtQueryInformationProcess(IntPtr h, int cls, IntPtr buf, int len, out int ret);
        [DllImport("kernel32.dll")] public static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
        [DllImport("kernel32.dll")] public static extern bool CloseHandle(IntPtr h);
        [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int v, int size);
        [DllImport("user32.dll")] public static extern bool AllowSetForegroundWindow(int pid);
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
        [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr h);
        [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder sb, int n);
        [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
        [DllImport("user32.dll")] public static extern IntPtr MonitorFromWindow(IntPtr h, uint flags);
        [DllImport("user32.dll")] public static extern bool GetMonitorInfo(IntPtr m, ref MONITORINFO mi);
        [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int attr, out int v, int size);
        [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
        [StructLayout(LayoutKind.Sequential)] public struct MONITORINFO { public int cbSize; public RECT rcMonitor; public RECT rcWork; public uint dwFlags; }

        public const int GWL_STYLE = -16, GWL_EXSTYLE = -20;
        public const long WS_CAPTION = 0x00C00000L, WS_EX_TOOLWINDOW = 0x80L, WS_EX_APPWINDOW = 0x40000L, WS_EX_TOPMOST = 0x8L;

        public static string CommandLine(int pid)
        {
            IntPtr h = OpenProcess(0x1000, false, pid);
            if (h == IntPtr.Zero) return null;
            try
            {
                int len;
                NtQueryInformationProcess(h, 60, IntPtr.Zero, 0, out len);
                if (len <= 0 || len > 1 << 20) return null;
                IntPtr buf = Marshal.AllocHGlobal(len);
                try
                {
                    if (NtQueryInformationProcess(h, 60, buf, len, out len) != 0) return null;
                    int n = (ushort)Marshal.ReadInt16(buf);
                    IntPtr s = Marshal.ReadIntPtr(buf, IntPtr.Size);
                    return s == IntPtr.Zero ? null : Marshal.PtrToStringUni(s, n / 2);
                }
                finally { Marshal.FreeHGlobal(buf); }
            }
            finally { CloseHandle(h); }
        }
    }

    class Hub : ApplicationContext
    {
        public static readonly string Home = Path.GetDirectoryName(Application.ExecutablePath);
        const string RUN_KEY = @"Software\Microsoft\Windows\CurrentVersion\Run";
        const string RUN_NAME = "DeskDorm";
        static readonly string[] RUN_NAMES_OLD = { };

        public List<Pet> Pets = new List<Pet>();
        public string Godot = "";
        public string Error = "";
        public HubForm Form;
        public bool Dry;
        public bool Ending;
        public bool Quitting;

        NotifyIcon tray;
        ContextMenuStrip trayMenu;
        Icon icon, trayIcon;
        ITaskbarList taskbar;
        System.Threading.Timer scanTimer;
        int scanning;
        readonly Dictionary<int, string> clCache = new Dictionary<int, string>();
        readonly Dictionary<string, KeyValuePair<DateTime, bool>> stayCache = new Dictionary<string, KeyValuePair<DateTime, bool>>();
        readonly string statePath = Path.Combine(Home, "hub_state.ini");
        bool tipShown;
        string lastPanel = "";
        IntPtr activePanel = IntPtr.Zero;
        DateTime panelLeftAt = DateTime.MinValue;
        readonly HashSet<string> restartIds = new HashSet<string>();
        readonly List<Pet> startQ = new List<Pet>();
        DateTime lastStart = DateTime.MinValue;
        Pet waitPet;
        DateTime waitSince, lastAsk;
        int waitGen, waitOk, asking;
        DateTime notBefore = DateTime.MinValue;
        System.Windows.Forms.Timer startTimer;
        public string Perf = "balanced";
        bool autoStart;

        public Hub(string[] args, bool dry)
        {
            Dry = dry;
            LoadConfig();
            LoadState();
            autoStart = ReadAutoStart();
            Form = new HubForm(this);
            if (dry) return;
            if (autoStart) try { SetAutoStart(true); } catch { }
            try { taskbar = (ITaskbarList)new TaskbarList(); taskbar.HrInit(); } catch { taskbar = null; }
            string ico = Path.Combine(Home, "hub.ico");
            try
            {
                icon = new Icon(ico);
                trayIcon = new Icon(ico, SystemInformation.SmallIconSize);
            }
            catch { icon = SystemIcons.Application; trayIcon = icon; }
            Form.Icon = icon;
            IntPtr h = Form.Handle;
            GC.KeepAlive(h);

            trayMenu = new ContextMenuStrip();
            trayMenu.Font = new Font("Microsoft YaHei UI", 9f);
            trayMenu.ImageScalingSize = new Size(HubForm.X(20), HubForm.X(20));
            trayMenu.Items.Add("…");
            trayMenu.Opening += delegate(object s, System.ComponentModel.CancelEventArgs e) { BuildTrayMenu(); e.Cancel = false; };
            tray = new NotifyIcon();
            tray.Icon = trayIcon;
            tray.Text = "DeskDorm";
            tray.ContextMenuStrip = trayMenu;
            tray.MouseClick += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Left) TrayClick(); };
            tray.Visible = true;

            ApplyScan(ScanCore());
            bool show = Array.IndexOf(args, "--tray") < 0;
            if (!show)
            {
                string pf = ReadPerfFile();
                notBefore = DateTime.Now.AddSeconds(pf == "quality" ? 5 : pf == "low" ? 15 : 8);
            }
            try { File.Delete(Path.Combine(Home, "hub_open.req")); File.Delete(Path.Combine(Home, "hub_open.req.take")); } catch { }
            try { File.WriteAllText(Path.Combine(Home, "hub_hide.ini"), "hide=0\n", new UTF8Encoding(false)); } catch { }
            bool reopen = Array.IndexOf(args, "--no-open") < 0;
            if (show && reopen && !Pets.Exists(delegate(Pet q) { return q.Running; }))
                foreach (Pet p in Pets)
                    if (p.WantOn) { p.PanelBoot = true; break; }
            if (reopen)
                foreach (Pet p in Pets)
                    if (p.WantOn && !p.Running) Open(p, false);
            scanTimer = new System.Threading.Timer(ScanWorker, null, 1500, 1500);
            Prio = ReadPrioFile();
            layerTimer = new System.Windows.Forms.Timer();
            layerTimer.Interval = 250;
            layerTimer.Tick += delegate { try { Layer(); } catch { } };
            layerTimer.Start();
            SystemEvents.SessionEnding += delegate { Ending = true; SaveState(); };
            if (show) ShowPanel(false, true);
        }

        void LoadConfig()
        {
            Godot = FindGodot(Home);
            string path = Path.Combine(Home, "pets.ini");
            if (!File.Exists(path)) { Error = "没找到 pets.ini"; return; }
            foreach (string raw in File.ReadAllLines(path, Encoding.UTF8))
            {
                string line = raw.Trim();
                if (line == "" || line.StartsWith(";") || line.StartsWith("#")) continue;
                int eq = line.IndexOf('=');
                if (eq < 0) continue;
                string key = line.Substring(0, eq).Trim().ToLowerInvariant();
                string val = line.Substring(eq + 1).Trim();
                if (key == "godot" && val != "") Godot = Path.GetFullPath(Path.Combine(Home, val));
                if (key != "pet") continue;
                string[] f = val.Split('|');
                if (f.Length < 5) continue;
                Pet p = new Pet();
                p.Name = f[0].Trim();
                p.Role = f[1].Trim();
                p.Dir = Path.GetFullPath(Path.Combine(Home, f[2].Trim())).TrimEnd('\\', '/');
                p.Id = f[3].Trim();
                try { p.Tint = ColorTranslator.FromHtml(f[4].Trim()); } catch { }
                p.DirKey = p.Dir.Replace('/', '\\').ToLowerInvariant();
                p.Port = PortFor(p.Id);
                p.DataDir = DataDirFor(p.Dir);
                LoadAvatar(p);
                Pets.Add(p);
            }
        }

        static string FindGodot(string home)
        {
            foreach (string d in new string[] { home, Path.Combine(home, ".."), Path.Combine(home, "..", "godot") })
            {
                try
                {
                    foreach (string f in Directory.GetFiles(Path.GetFullPath(d), "Godot*.exe"))
                        if (f.IndexOf("console", StringComparison.OrdinalIgnoreCase) < 0) return f;
                }
                catch { }
            }
            return "";
        }

        public static int PortFor(string id)
        {
            uint h = 5381;
            for (int i = 0; i < id.Length; i++)
            {
                uint c;
                if (char.IsHighSurrogate(id[i]) && i + 1 < id.Length) { c = (uint)char.ConvertToUtf32(id[i], id[i + 1]); i++; }
                else c = id[i];
                unchecked { h = h * 33 + c; }
            }
            return 47600 + (int)(h % 300);
        }

        static string DataDirFor(string dir)
        {
            try
            {
                foreach (string l in File.ReadAllLines(Path.Combine(dir, "project.godot"), Encoding.UTF8))
                    if (l.StartsWith("config/name="))
                        return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
                                            "Godot", "app_userdata", l.Substring(12).Trim().Trim('"'));
            }
            catch { }
            return "";
        }

        static void LoadAvatar(Pet p)
        {
            string f = Path.Combine(p.Dir, "icon.png");
            if (!File.Exists(f)) return;
            try
            {
                using (MemoryStream ms = new MemoryStream(File.ReadAllBytes(f)))
                using (Image src = Image.FromStream(ms))
                {
                    p.Avatar = Scaled(src, HubForm.X(64), false);
                    p.AvatarOff = Scaled(src, HubForm.X(64), true);
                    p.AvatarSmall = Scaled(src, HubForm.X(20), false);
                }
            }
            catch { }
        }

        static Bitmap Scaled(Image src, int d, bool off)
        {
            Bitmap b = new Bitmap(d, d, PixelFormat.Format32bppPArgb);
            using (Graphics g = Graphics.FromImage(b))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.SmoothingMode = SmoothingMode.AntiAlias;
                ImageAttributes ia = new ImageAttributes();
                ia.SetWrapMode(WrapMode.TileFlipXY);
                if (off)
                {
                    float k = 0.75f, a = 1f - k;
                    ColorMatrix cm = new ColorMatrix(new float[][] {
                        new float[] { a + k * 0.30f, k * 0.30f, k * 0.30f, 0, 0 },
                        new float[] { k * 0.59f, a + k * 0.59f, k * 0.59f, 0, 0 },
                        new float[] { k * 0.11f, k * 0.11f, a + k * 0.11f, 0, 0 },
                        new float[] { 0, 0, 0, 0.5f, 0 },
                        new float[] { 0.06f, 0.06f, 0.06f, 0, 1 } });
                    ia.SetColorMatrix(cm);
                }
                g.DrawImage(src, new Rectangle(0, 0, d, d), 0, 0, src.Width, src.Height, GraphicsUnit.Pixel, ia);
            }
            return b;
        }

        void LoadState()
        {
            if (!File.Exists(statePath)) return;
            try
            {
                HashSet<string> on = new HashSet<string>();
                foreach (string raw in File.ReadAllLines(statePath, Encoding.UTF8))
                {
                    string l = raw.Trim();
                    if (l.StartsWith("on="))
                        foreach (string id in l.Substring(3).Split(',')) if (id.Trim() != "") on.Add(id.Trim());
                    if (l == "tip=1") tipShown = true;
                }
                foreach (Pet p in Pets) p.WantOn = on.Contains(p.Id);
            }
            catch { }
        }

        public void SaveState()
        {
            if (Dry) return;
            try
            {
                List<string> on = new List<string>();
                foreach (Pet p in Pets) if (p.WantOn) on.Add(p.Id);
                File.WriteAllText(statePath, "; DeskDorm 记的：上次开着哪几只（下次开管理器照这个开）\r\non=" + string.Join(",", on.ToArray())
                                  + "\r\ntip=" + (tipShown ? "1" : "0") + "\r\n", new UTF8Encoding(false));
            }
            catch { }
        }

        public bool AutoStart
        {
            get { return ReadAutoStart(); }
            set
            {
                try
                {
                    using (RegistryKey k = Registry.CurrentUser.CreateSubKey(RUN_KEY))
                    {
                        if (value) k.SetValue(RUN_NAME, "\"" + HubExe() + "\" --tray");
                        else k.DeleteValue(RUN_NAME, false);
                        foreach (string o in RUN_NAMES_OLD) k.DeleteValue(o, false);
                    }
                    autoStart = value;
                }
                catch (Exception e) { Error = "开机自动打开没设上：" + e.Message; }
                Refresh();
            }
        }

        static string HubExe()
        {
            string f = Path.Combine(Home, "DeskDorm.exe");
            return File.Exists(f) ? f : Application.ExecutablePath;
        }

        static bool ReadAutoStart()
        {
            try
            {
                using (RegistryKey k = Registry.CurrentUser.OpenSubKey(RUN_KEY))
                    return k != null && (k.GetValue(RUN_NAME) != null || Array.Exists(RUN_NAMES_OLD, o => k.GetValue(o) != null));
            }
            catch { return false; }
        }

        string Match(int pid)
        {
            lock (clCache)
            {
                string m;
                if (clCache.TryGetValue(pid, out m)) return m;
            }
            string found = "";
            string cl = Native.CommandLine(pid);
            if (cl != null)
            {
                string c = cl.Replace('/', '\\').ToLowerInvariant();
                if (c.Contains("godot") && !c.Contains("--headless") && !IsEditor(c))
                    foreach (Pet p in Pets)
                    {
                        int i = c.IndexOf(p.DirKey);
                        if (i < 0) continue;
                        int e = i + p.DirKey.Length;
                        if (e == c.Length || c[e] == '"' || c[e] == ' ' || (c[e] == '\\' && (e + 1 == c.Length || c[e + 1] == '"' || c[e + 1] == ' ')))
                            found = p.Id;
                    }
            }
            lock (clCache) clCache[pid] = found;
            return found;
        }

        static bool IsEditor(string c)
        {
            string s = " " + c.Replace("\"", " ") + " ";
            return s.Contains(" -e ") || s.Contains(" --editor ") || s.Contains(" -p ") || s.Contains(" --project-manager ");
        }

        public ScanResult ScanCore()
        {
            ScanResult r = new ScanResult();
            foreach (Pet p in Pets) r.Pids[p.Id] = new List<int>();
            HashSet<int> alive = new HashSet<int>();
            foreach (Process pr in Process.GetProcesses())
            {
                using (pr)
                {
                    string name;
                    try { name = pr.ProcessName; } catch { continue; }
                    if (!name.StartsWith("Godot", StringComparison.OrdinalIgnoreCase)) continue;
                    alive.Add(pr.Id);
                    string m = Match(pr.Id);
                    if (m != "") r.Pids[m].Add(pr.Id);
                }
            }
            lock (clCache)
            {
                List<int> dead = new List<int>();
                foreach (int pid in clCache.Keys) if (!alive.Contains(pid)) dead.Add(pid);
                foreach (int pid in dead) clCache.Remove(pid);
            }
            foreach (Pet p in Pets) r.Stay[p.Id] = ReadStay(p);
            return r;
        }

        bool ReadStay(Pet p)
        {
            if (p.DataDir == "") return false;
            string f = Path.Combine(p.DataDir, "pet_settings.cfg");
            try
            {
                FileInfo fi = new FileInfo(f);
                if (!fi.Exists) return false;
                KeyValuePair<DateTime, bool> c;
                if (stayCache.TryGetValue(f, out c) && c.Key == fi.LastWriteTimeUtc) return c.Value;
                bool stay = false, inPet = false;
                using (FileStream fs = new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
                using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                {
                    string l;
                    while ((l = sr.ReadLine()) != null)
                    {
                        if (l.StartsWith("[")) inPet = l.Trim() == "[pet]";
                        else if (inPet && l.StartsWith("stay=")) stay = l.Substring(5).Trim() == "true";
                    }
                }
                stayCache[f] = new KeyValuePair<DateTime, bool>(fi.LastWriteTimeUtc, stay);
                return stay;
            }
            catch { return false; }
        }

        void ScanWorker(object _)
        {
            if (Interlocked.Exchange(ref scanning, 1) == 1) return;
            try
            {
                ScanResult r = ScanCore();
                if (Form.IsHandleCreated)
                    Form.BeginInvoke(new Action(delegate { ApplyScan(r); }));
            }
            catch { }
            finally { Interlocked.Exchange(ref scanning, 0); }
        }

        void Kick() { ThreadPool.QueueUserWorkItem(ScanWorker); }

        public void ApplyScan(ScanResult r)
        {
            DateTime now = DateTime.Now;
            bool save = false;
            foreach (Pet p in Pets)
            {
                bool was = p.Running;
                p.Pids = r.Pids[p.Id];
                bool st;
                if (r.Stay.TryGetValue(p.Id, out st)) p.Stay = st;
                if (p.Running)
                {
                    p.GoneAt = DateTime.MinValue;
                    if (p.Busy == "opening") p.Busy = "";
                    if (p.CloseWhenUp) { p.CloseWhenUp = false; Close(p, false); }
                    else if (!was && !p.WantOn && !Ending) { p.WantOn = true; save = true; }
                    if (p.Busy == "closing")
                    {
                        double t = (now - p.BusySince).TotalSeconds;
                        bool old = false;
                        foreach (int pid in p.Pids) if (p.ClosePids.ContainsKey(pid)) old = true;
                        if (!old)
                        {
                            p.Busy = "";
                            restartIds.Remove(p.Id);
                        }
                        else
                        {
                            if (t > 7 && !p.SentClose)
                            {
                                p.SentClose = true;
                                foreach (KeyValuePair<int, DateTime> kv in p.ClosePids) if (p.Pids.Contains(kv.Key)) TryClose(kv.Key, kv.Value);
                            }
                            if (t > 12) foreach (KeyValuePair<int, DateTime> kv in p.ClosePids) if (p.Pids.Contains(kv.Key)) TryKill(kv.Key, kv.Value);
                        }
                    }
                }
                else
                {
                    bool byUs = p.Busy == "closing";
                    if (byUs) p.Busy = "";
                    if (byUs && restartIds.Remove(p.Id)) Open(p, false);
                    if (p.Busy == "opening" && !startQ.Contains(p) && (now - p.BusySince).TotalSeconds > 30)
                    {
                        p.Busy = "";
                        if (!p.CloseWhenUp) { p.Note = "没打开，再点一次试试"; FailTip(p); }
                        p.CloseWhenUp = false;
                    }
                    if (was && !byUs && !Ending) p.GoneAt = now;
                    if (p.GoneAt != DateTime.MinValue && (now - p.GoneAt).TotalSeconds > 5)
                    {
                        p.GoneAt = DateTime.MinValue;
                        if (!Ending && p.WantOn) { p.WantOn = false; save = true; }
                    }
                }
            }
            if (!Dry) TuckAll();
            if (save) SaveState();
            if (!Dry && !Quitting && File.Exists(Path.Combine(Home, "hub_open.req"))) TakeOpenRequests();
            Refresh();
        }

        static bool SameProc(int pid, DateTime start)
        {
            try
            {
                using (Process pr = Process.GetProcessById(pid))
                    return !pr.HasExited && (start == DateTime.MinValue || pr.StartTime == start);
            }
            catch { return false; }
        }

        static DateTime StartOf(int pid)
        {
            try { using (Process pr = Process.GetProcessById(pid)) return pr.StartTime; } catch { return DateTime.MinValue; }
        }

        static void TryClose(int pid, DateTime start)
        {
            try { using (Process pr = Process.GetProcessById(pid)) if (start == DateTime.MinValue || pr.StartTime == start) pr.CloseMainWindow(); } catch { }
        }

        static void TryKill(int pid, DateTime start)
        {
            try { using (Process pr = Process.GetProcessById(pid)) if (start == DateTime.MinValue || pr.StartTime == start) pr.Kill(); } catch { }
        }

        static void TryClose(int pid)
        {
            try { using (Process pr = Process.GetProcessById(pid)) pr.CloseMainWindow(); } catch { }
        }

        static void TryKill(int pid)
        {
            try { using (Process pr = Process.GetProcessById(pid)) pr.Kill(); } catch { }
        }

        public void TuckAll()
        {
            HashSet<uint> pids = new HashSet<uint>();
            foreach (Pet p in Pets) foreach (int pid in p.Pids) pids.Add((uint)pid);
            if (pids.Count == 0) return;
            List<IntPtr> hs = new List<IntPtr>();
            Native.EnumWindows(delegate(IntPtr h, IntPtr l)
            {
                uint pid;
                Native.GetWindowThreadProcessId(h, out pid);
                if (pids.Contains(pid)) hs.Add(h);
                return true;
            }, IntPtr.Zero);
            foreach (IntPtr h in hs) { Tuck(h); KeepTop(h); }
        }

        public bool Tuck(IntPtr h)
        {
            if (!Native.IsWindowVisible(h) || Native.GetWindow(h, 4) != IntPtr.Zero) return false;
            long ex = Native.GetWindowLongPtr(h, Native.GWL_EXSTYLE).ToInt64();
            long want = (ex | Native.WS_EX_TOOLWINDOW) & ~Native.WS_EX_APPWINDOW;
            if (want == ex) return false;
            Native.SetWindowLongPtr(h, Native.GWL_EXSTYLE, new IntPtr(want));
            Native.SetWindowPos(h, IntPtr.Zero, 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0004 | 0x0010 | 0x0020);
            if (taskbar != null) try { taskbar.DeleteTab(h); } catch { }
            return true;
        }

        readonly HashSet<IntPtr> topStuck = new HashSet<IntPtr>();

        public bool KeepTop(IntPtr h)
        {
            if (!Native.IsWindowVisible(h) || Native.GetWindow(h, 4) != IntPtr.Zero) return false;
            if (IsPanelWin(h)) return false;
            if (Prio == "yield" || ClassOf(h) != "Engine") return false;
            if ((Native.GetWindowLongPtr(h, Native.GWL_EXSTYLE).ToInt64() & Native.WS_EX_TOPMOST) != 0) return false;
            Native.SetWindowPos(h, new IntPtr(-2), 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0010);
            Native.SetWindowPos(h, new IntPtr(-1), 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0010);
            bool ok = (Native.GetWindowLongPtr(h, Native.GWL_EXSTYLE).ToInt64() & Native.WS_EX_TOPMOST) != 0;
            if (ok) topStuck.Remove(h);
            else if (!topStuck.Add(h)) return false;
            try
            {
                uint pid;
                Native.GetWindowThreadProcessId(h, out pid);
                string who = "?";
                foreach (Pet p in Pets) if (p.Pids.Contains((int)pid)) who = p.Id;
                File.AppendAllText(Path.Combine(Home, "hub_top.log"),
                    string.Format("{0:yyyy-MM-dd HH:mm:ss} {1} 掉了置顶，补{2}\r\n", DateTime.Now, who, ok ? "上了" : "不上"), new UTF8Encoding(false));
            }
            catch { }
            return ok;
        }

        static readonly string[] TrayClasses = { "Shell_TrayWnd", "Shell_SecondaryTrayWnd" };

        public static void UnderTaskbar(IntPtr h)
        {
            HashSet<IntPtr> trays = new HashSet<IntPtr>();
            foreach (string cls in TrayClasses)
                for (IntPtr t = Native.FindWindowEx(IntPtr.Zero, IntPtr.Zero, cls, null); t != IntPtr.Zero; t = Native.FindWindowEx(IntPtr.Zero, t, cls, null))
                    if ((Native.GetWindowLongPtr(t, Native.GWL_EXSTYLE).ToInt64() & Native.WS_EX_TOPMOST) != 0) trays.Add(t);
            if (trays.Count == 0) return;
            IntPtr low = IntPtr.Zero;
            int lowAt = -1, at = -1, i = 0;
            for (IntPtr w = Native.GetTopWindow(IntPtr.Zero); w != IntPtr.Zero && i < 4000; w = Native.GetWindow(w, 2), i++)
            {
                if ((Native.GetWindowLongPtr(w, Native.GWL_EXSTYLE).ToInt64() & Native.WS_EX_TOPMOST) == 0) break;
                if (w == h) at = i;
                if (trays.Contains(w)) { low = w; lowAt = i; }
            }
            if (low != IntPtr.Zero && at >= 0 && at < lowAt)
                Native.SetWindowPos(h, low, 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0010);
        }

        public void OnShell(int code, IntPtr h)
        {
            if (Dry || (code != 1 && code != 4 && code != 6 && code != 13)) return;
            if (code == 4) NoteActive(h);
            uint pid;
            Native.GetWindowThreadProcessId(h, out pid);
            Pet owner = null;
            foreach (Pet p in Pets) if (p.Pids.Contains((int)pid)) owner = p;
            if (owner == null)
            {
                string m = Match((int)pid);
                if (m == "") return;
                foreach (Pet p in Pets)
                    if (p.Id == m)
                    {
                        owner = p;
                        p.Pids.Add((int)pid);
                        if (p.Busy == "opening") p.Busy = "";
                    }
                Refresh();
            }
            Tuck(h);
            KeepTop(h);
            Layer();
        }

        public string Prio = "top";
        readonly string prioPath = Path.Combine(Home, "hub_prio.ini");

        public bool HideAll;

        public void SetHide(bool on)
        {
            HideAll = on;
            try { File.WriteAllText(Path.Combine(Home, "hub_hide.ini"), "; DeskDorm 写的：全部藏起来开着没有（桌宠面板上的按钮读它）\nhide=" + (on ? "1" : "0") + "\n", new UTF8Encoding(false)); } catch { }
            Layer();
            Refresh();
        }
        DateTime prioStamp = DateTime.MinValue;
        System.Windows.Forms.Timer layerTimer;
        readonly List<string> petOrder = new List<string>();
        readonly Dictionary<string, string> told = new Dictionary<string, string>();
        readonly Dictionary<string, DateTime> telling = new Dictionary<string, DateTime>();
        readonly Dictionary<int, bool> shellPids = new Dictionary<int, bool>();
        int fixesThisSec;
        DateTime fixSec = DateTime.MinValue;
        public string LayerNote = "";
        static readonly string[] ShellProcs = { "explorer", "ShellExperienceHost", "StartMenuExperienceHost", "SearchHost", "SearchApp",
                                                "TextInputHost", "ShellHost", "LockApp", "Widgets", "PhoneExperienceHost" };
        static readonly string[] SkipClasses = { "Progman", "WorkerW", "Shell_TrayWnd", "Shell_SecondaryTrayWnd" };

        public static string PrioLabel(string p) { return p == "front" ? "最前" : p == "yield" ? "让路" : "置顶"; }

        public static string ReadPrioFile()
        {
            try
            {
                foreach (string raw in File.ReadAllLines(Path.Combine(Home, "hub_prio.ini"), Encoding.UTF8))
                {
                    string l = raw.Trim();
                    if (l.StartsWith("prio="))
                    {
                        string v = l.Substring(5).Trim();
                        if (v == "front" || v == "top" || v == "yield") return v;
                    }
                }
            }
            catch { }
            return "top";
        }

        public static void WritePrioFile(string p)
        {
            File.WriteAllText(Path.Combine(Home, "hub_prio.ini"),
                "; 桌宠在窗口的哪一层（三只一起）：front 最前 / top 置顶 / yield 让路。任务栏、开始菜单任何一档都盖着桌宠；全屏的那块屏上桌宠躲起来\r\n"
                + "; 面板「桌宠们」那页、托盘右键都能改（DeskDorm.exe --priority front|top|yield）\r\nprio=" + p + "\r\n", new UTF8Encoding(false));
        }

        public static string PerfLabel(string p) { return p == "quality" ? "高性能" : p == "low" ? "省电" : "均衡"; }

        public static string ReadPerfFile()
        {
            try
            {
                string f = Path.Combine(Home, "hub_perf.ini");
                if (File.Exists(f))
                    foreach (string raw in File.ReadAllLines(f, Encoding.UTF8))
                    {
                        string l = raw.Trim();
                        if (l.StartsWith("profile="))
                        {
                            string v = l.Substring(8).Trim();
                            if (v == "quality" || v == "balanced" || v == "low") return v;
                        }
                    }
            }
            catch { }
            return "balanced";
        }

        public static void WritePerfFile(string p)
        {
            File.WriteAllText(Path.Combine(Home, "hub_perf.ini"),
                "; 性能三档（三只一起，图不变，只管后台占 CPU、显存的激进程度）：quality 高性能 / balanced 均衡（默认）/ low 省电\r\n"
                + "; 省电：动作只留两段在显存里；白龙、哈基米被拎着最多 60 帧、看鼠标 30 帧；小克站着没人理时 15 帧；DeskDorm 开她们时隔得更开\r\n"
                + "; 面板「桌宠们」那页、托盘右键都能改（DeskDorm.exe --perf quality|balanced|low）；桌宠每 2 秒看一眼这个文件\r\nprofile=" + p + "\r\n",
                new UTF8Encoding(false));
        }

        public void SetPerf(string p)
        {
            if (p != "quality" && p != "balanced" && p != "low") return;
            try { WritePerfFile(p); } catch { }
            Perf = p;
        }

        public static int ReadFpsFile()
        {
            try
            {
                string f = Path.Combine(Home, "hub_fps.ini");
                if (File.Exists(f))
                    foreach (string raw in File.ReadAllLines(f, Encoding.UTF8))
                    {
                        string l = raw.Trim();
                        int v;
                        if (l.StartsWith("fps=") && int.TryParse(l.Substring(4).Trim(), out v) && (v == 15 || v == 30 || v == 60)) return v;
                    }
            }
            catch { }
            return 15;
        }

        public static void WriteFpsFile(int v)
        {
            File.WriteAllText(Path.Combine(Home, "hub_fps.ini"),
                "; 动作帧数（三只一起）：每秒换几张图。15 默认、最省；30 顺一倍、显存约两倍；60 最顺、显存约四倍\r\n"
                + "; 每档一套图（没装那一档的那只照旧用 15）；换了以后开着的几只重开一遍。面板「桌宠们」那页、托盘右键都能改（DeskDorm.exe --fps 15|30|60）\r\nfps=" + v + "\r\n",
                new UTF8Encoding(false));
        }

        public void SetFps(int v)
        {
            if (v != 15 && v != 30 && v != 60) return;
            if (v == ReadFpsFile()) return;
            try { WriteFpsFile(v); } catch { return; }
            RestartAll(true);
        }

        public void SetPrio(string p)
        {
            if (p != "front" && p != "top" && p != "yield") return;
            try { WritePrioFile(p); } catch { }
            Prio = p;
            prioStamp = DateTime.MinValue;
            Layer();
        }

        void ReadPrio()
        {
            try
            {
                FileInfo fi = new FileInfo(prioPath);
                DateTime t = fi.Exists ? fi.LastWriteTimeUtc : DateTime.MinValue;
                if (t == prioStamp && prioStamp != DateTime.MinValue) return;
                prioStamp = t == DateTime.MinValue ? new DateTime(1, 1, 2) : t;
                Prio = ReadPrioFile();
            }
            catch { }
        }

        static string ClassOf(IntPtr h)
        {
            StringBuilder sb = new StringBuilder(128);
            Native.GetClassName(h, sb, 128);
            return sb.ToString();
        }

        static bool Cloaked(IntPtr h)
        {
            int v = 0;
            try { if (Native.DwmGetWindowAttribute(h, 14, out v, 4) != 0) return false; } catch { return false; }
            return v != 0;
        }

        static long Ex(IntPtr h) { return Native.GetWindowLongPtr(h, Native.GWL_EXSTYLE).ToInt64(); }
        static long Style(IntPtr h) { return Native.GetWindowLongPtr(h, Native.GWL_STYLE).ToInt64(); }

        public const string PANEL_MARK = " · 面板";
        static string TitleOf(IntPtr h)
        {
            StringBuilder s = new StringBuilder(256);
            Native.InternalGetWindowText(h, s, s.Capacity);
            return s.ToString();
        }
        static bool IsPanelWin(IntPtr h) { return TitleOf(h).EndsWith(PANEL_MARK) || (Style(h) & Native.WS_CAPTION) == Native.WS_CAPTION; }
        static bool Topmost(IntPtr h) { return (Ex(h) & Native.WS_EX_TOPMOST) != 0; }

        bool IsShellPid(int pid)
        {
            bool v;
            if (shellPids.TryGetValue(pid, out v)) return v;
            v = false;
            try
            {
                using (Process pr = Process.GetProcessById(pid))
                    foreach (string n in ShellProcs) if (string.Equals(pr.ProcessName, n, StringComparison.OrdinalIgnoreCase)) v = true;
            }
            catch { }
            if (shellPids.Count > 400) shellPids.Clear();
            shellPids[pid] = v;
            return v;
        }

        void Tell(Pet p, string kind, string msg)
        {
            string key = p.Id + ":" + (p.Pids.Count > 0 ? p.Pids[0] : 0) + " " + kind, was;
            if (told.TryGetValue(key, out was) && was == msg) return;
            DateTime t;
            if (telling.TryGetValue(key, out t) && (DateTime.Now - t).TotalSeconds < 2) return;
            telling[key] = DateTime.Now;
            int port = p.Port;
            string id = p.Id;
            ThreadPool.QueueUserWorkItem(delegate
            {
                bool ok = Knock(port, id, msg) == "same";
                try
                {
                    Form.BeginInvoke(new Action(delegate
                    {
                        if (ok) told[key] = msg;
                        else told.Remove(key);
                        telling.Remove(key);
                    }));
                }
                catch { }
            });
        }

        bool Fix()
        {
            DateTime now = DateTime.Now;
            if ((now - fixSec).TotalSeconds >= 1) { fixSec = now; fixesThisSec = 0; }
            return ++fixesThisSec <= 8;
        }

        const uint SWP_KEEP = 0x0001 | 0x0002 | 0x0010;
        static readonly IntPtr HWND_TOPMOST = new IntPtr(-1), HWND_NOTOPMOST = new IntPtr(-2);

        void Collect(Dictionary<int, Pet> byPid, out List<IntPtr> z, out Dictionary<IntPtr, int> at, out Dictionary<IntPtr, Pet> body, out Dictionary<IntPtr, Pet> panel)
        {
            z = new List<IntPtr>();
            for (IntPtr w = Native.GetTopWindow(IntPtr.Zero); w != IntPtr.Zero && z.Count < 8000; w = Native.GetWindow(w, 2)) z.Add(w);
            body = new Dictionary<IntPtr, Pet>();
            panel = new Dictionary<IntPtr, Pet>();
            at = new Dictionary<IntPtr, int>();
            for (int i = 0; i < z.Count; i++)
            {
                IntPtr w = z[i];
                at[w] = i;
                uint pid;
                Native.GetWindowThreadProcessId(w, out pid);
                Pet p;
                if (!byPid.TryGetValue((int)pid, out p) || Native.GetWindow(w, 4) != IntPtr.Zero || ClassOf(w) != "Engine") continue;
                if (IsPanelWin(w)) { if (Native.IsWindowVisible(w)) panel[w] = p; }
                else if (!body.ContainsValue(p)) body[w] = p;
            }
        }

        Dictionary<IntPtr, bool> DetectFs(List<IntPtr> z, Dictionary<IntPtr, Pet> body, Dictionary<IntPtr, Pet> panel, StringBuilder note)
        {
            Dictionary<IntPtr, bool> monFs = new Dictionary<IntPtr, bool>();
            foreach (IntPtr w in z)
            {
                if (body.ContainsKey(w) || panel.ContainsKey(w) || (Form.IsHandleCreated && w == Form.Handle)) continue;
                if (!Native.IsWindowVisible(w) || Native.IsIconic(w) || Cloaked(w)) continue;
                long ex = Ex(w);
                if ((ex & (0x20L | 0x80L | 0x08000000L)) != 0) continue;
                if (Array.IndexOf(SkipClasses, ClassOf(w)) >= 0) continue;
                Native.RECT r;
                if (!Native.GetWindowRect(w, out r)) continue;
                IntPtr mon = Native.MonitorFromWindow(w, 2);
                if (mon == IntPtr.Zero || monFs.ContainsKey(mon)) continue;
                Native.MONITORINFO mi = new Native.MONITORINFO();
                mi.cbSize = Marshal.SizeOf(typeof(Native.MONITORINFO));
                if (!Native.GetMonitorInfo(mon, ref mi)) continue;
                Native.RECT m = mi.rcMonitor;
                long ix = Math.Max(0, Math.Min(r.R, m.R) - Math.Max(r.L, m.L)), iy = Math.Max(0, Math.Min(r.B, m.B) - Math.Max(r.T, m.T));
                if (ix * iy * 2 < (long)(m.R - m.L) * (m.B - m.T)) continue;
                bool fs = r.L <= m.L && r.T <= m.T && r.R >= m.R && r.B >= m.B && !Native.IsZoomed(w) && (Style(w) & Native.WS_CAPTION) != Native.WS_CAPTION;
                monFs[mon] = fs;
                if (fs) note.AppendFormat("全屏：{0}（{1}）在 {2},{3} 那块屏；", ClassOf(w), w, m.L, m.T);
            }
            return monFs;
        }

        public string FsReport()
        {
            Dictionary<int, Pet> byPid = new Dictionary<int, Pet>();
            foreach (Pet p in Pets) foreach (int pid in p.Pids) byPid[pid] = p;
            List<IntPtr> z;
            Dictionary<IntPtr, int> at;
            Dictionary<IntPtr, Pet> body, panel;
            Collect(byPid, out z, out at, out body, out panel);
            StringBuilder note = new StringBuilder();
            Dictionary<IntPtr, bool> monFs = DetectFs(z, body, panel, note);
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("全屏：" + (note.Length > 0 ? note.ToString() : "没有") + "（看了 " + monFs.Count + " 块屏）");
            foreach (KeyValuePair<IntPtr, Pet> kv in body)
            {
                bool fsOn;
                monFs.TryGetValue(Native.MonitorFromWindow(kv.Key, 2), out fsOn);
                sb.AppendLine(string.Format("{0}：本体 {1}，{2}，在第 {3} 层{4}", kv.Value.Name, kv.Key, Native.IsWindowVisible(kv.Key) ? "看得见" : "藏着", at[kv.Key], fsOn ? "，那块屏全屏 → 躲" : ""));
            }
            foreach (KeyValuePair<IntPtr, Pet> kv in panel) sb.AppendLine(kv.Value.Name + "：面板开着，在第 " + at[kv.Key] + " 层" + (Topmost(kv.Key) ? "（置顶）" : ""));
            return sb.ToString();
        }

        public void Layer()
        {
            if (Dry || Quitting) return;
            ReadPrio();
            Dictionary<int, Pet> byPid = new Dictionary<int, Pet>();
            foreach (Pet p in Pets) foreach (int pid in p.Pids) byPid[pid] = p;
            if (byPid.Count == 0) { LayerNote = "一只都没开"; return; }

            List<IntPtr> z;
            Dictionary<IntPtr, int> at;
            Dictionary<IntPtr, Pet> body, panel;
            Collect(byPid, out z, out at, out body, out panel);
            StringBuilder note = new StringBuilder();
            Dictionary<IntPtr, bool> monFs = DetectFs(z, body, panel, note);
            foreach (KeyValuePair<IntPtr, Pet> kv in body)
            {
                bool fsOn;
                monFs.TryGetValue(Native.MonitorFromWindow(kv.Key, 2), out fsOn);
                Tell(kv.Value, "fs", fsOn || HideAll ? "fs 1" : "fs 0");
            }

            bool top = Prio != "yield";
            foreach (Pet p in Pets) if (p.Running) Tell(p, "top", top ? "top 1" : "top 0");
            IntPtr fg = Native.GetForegroundWindow();
            if (!top)
            {
                foreach (IntPtr w in body.Keys) if (Native.IsWindowVisible(w) && Topmost(w) && Fix()) Native.SetWindowPos(w, HWND_NOTOPMOST, 0, 0, 0, 0, SWP_KEEP);
                foreach (IntPtr w in panel.Keys) if (Topmost(w) && Fix()) Native.SetWindowPos(w, HWND_NOTOPMOST, 0, 0, 0, 0, SWP_KEEP);
                LayerNote = "让路；" + note;
                return;
            }
            foreach (IntPtr w in panel.Keys)
                if (Topmost(w) && Fix()) Native.SetWindowPos(w, HWND_NOTOPMOST, 0, 0, 0, 0, SWP_KEEP);
            List<IntPtr> bodies = new List<IntPtr>();
            foreach (KeyValuePair<IntPtr, Pet> kv in body) if (Native.IsWindowVisible(kv.Key)) bodies.Add(kv.Key);
            if (bodies.Count == 0) { LayerNote = PrioLabel(Prio) + "；" + note; return; }
            bodies.Sort(delegate(IntPtr a, IntPtr b)
            {
                int ia = petOrder.IndexOf(body[a].Id), ib = petOrder.IndexOf(body[b].Id);
                if (ia < 0) ia = 99;
                if (ib < 0) ib = 99;
                return ia != ib ? ia.CompareTo(ib) : at[a].CompareTo(at[b]);
            });
            bool dropped = false;
            foreach (IntPtr w in bodies)
                if (!Topmost(w) && Fix())
                {
                    KeepTop(w);
                    dropped = true;
                }
            if (dropped) { LayerNote = PrioLabel(Prio) + "：补置顶；" + note; return; }

            uint fgPid;
            Native.GetWindowThreadProcessId(fg, out fgPid);
            int highBody = int.MaxValue, lowBody = -1;
            foreach (IntPtr w in bodies) { highBody = Math.Min(highBody, at[w]); lowBody = Math.Max(lowBody, at[w]); }
            List<int> trays = new List<int>();
            int lastOther = -1, firstFree = -1;
            for (int i = 0; i < z.Count; i++)
            {
                IntPtr w = z[i];
                if (!Topmost(w)) break;
                if (body.ContainsKey(w) || panel.ContainsKey(w)) continue;
                if (!Native.IsWindowVisible(w) || Cloaked(w)) continue;
                string cls = ClassOf(w);
                if (cls == "Shell_TrayWnd" || cls == "Shell_SecondaryTrayWnd") trays.Add(i);
                lastOther = i;
                uint pid;
                Native.GetWindowThreadProcessId(w, out pid);
                bool guarded = cls == "Shell_TrayWnd" || cls == "Shell_SecondaryTrayWnd" || cls == "#32768" || cls == "tooltips_class32"
                               || pid == fgPid || IsShellPid((int)pid);
                if (!guarded && firstFree < 0) firstFree = i;
            }
            IntPtr after;
            int anchorBelow;
            if (Prio == "front" && firstFree >= 0)
            {
                anchorBelow = firstFree - 1;
                while (anchorBelow >= 0 && body.ContainsKey(z[anchorBelow])) anchorBelow--;
                after = anchorBelow >= 0 ? z[anchorBelow] : HWND_TOPMOST;
            }
            else
            {
                anchorBelow = lastOther;
                after = lastOther >= 0 ? z[lastOther] : HWND_TOPMOST;
            }
            bool ok = true;
            int expect = anchorBelow;
            foreach (IntPtr w in bodies)
            {
                int i = at[w];
                if (i <= expect) { ok = false; break; }
                for (int k = expect + 1; k < i; k++)
                    if (Native.IsWindowVisible(z[k]) && !Cloaked(z[k]) && !body.ContainsKey(z[k])) { ok = false; break; }
                if (!ok) break;
                expect = i;
            }
            bool trayLow = false;
            foreach (int ti in trays) if (ti > highBody) trayLow = true;
            if (ok && !trayLow) { LayerNote = PrioLabel(Prio) + "：对的；" + note; return; }
            if (!Fix()) return;
            if (trayLow && Prio == "front")
                foreach (int ti in trays) Native.SetWindowPos(z[ti], HWND_TOPMOST, 0, 0, 0, 0, SWP_KEEP);
            IntPtr prev = after;
            foreach (IntPtr w in bodies)
            {
                Native.SetWindowPos(w, prev, 0, 0, 0, 0, SWP_KEEP);
                prev = w;
            }
            LayerNote = PrioLabel(Prio) + "：重排了；" + note;
        }

        public string LayerReport()
        {
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("档位：" + PrioLabel(ReadPrioFile()) + "（" + ReadPrioFile() + "）");
            Dictionary<int, Pet> byPid = new Dictionary<int, Pet>();
            foreach (Pet p in Pets) foreach (int pid in p.Pids) byPid[pid] = p;
            int i = 0;
            for (IntPtr w = Native.GetTopWindow(IntPtr.Zero); w != IntPtr.Zero && i < 8000; w = Native.GetWindow(w, 2), i++)
            {
                if (!Native.IsWindowVisible(w) || Cloaked(w)) continue;
                uint pid;
                Native.GetWindowThreadProcessId(w, out pid);
                Pet p;
                string who = byPid.TryGetValue((int)pid, out p) ? "【" + p.Name + (IsPanelWin(w) ? "的面板" : "") + "】" : "";
                Native.RECT r;
                Native.GetWindowRect(w, out r);
                if (who == "" && !Topmost(w) && i > 60) continue;
                sb.AppendLine(string.Format("{0,4} {1}{2} {3} pid{4} [{5},{6} {7}x{8}]{9}{10}", i, Topmost(w) ? "置顶 " : "     ", who, ClassOf(w), pid,
                    r.L, r.T, r.R - r.L, r.B - r.T, Native.IsZoomed(w) ? " 最大化" : "", (Style(w) & Native.WS_CAPTION) == Native.WS_CAPTION ? " 有标题栏" : ""));
            }
            return sb.ToString();
        }

        Pet PanelOwner(IntPtr h)
        {
            if (!Native.IsWindowVisible(h) || Native.GetWindow(h, 4) != IntPtr.Zero) return null;
            if (!IsPanelWin(h)) return null;
            uint pid;
            Native.GetWindowThreadProcessId(h, out pid);
            foreach (Pet p in Pets) if (p.Pids.Contains((int)pid)) return p;
            return null;
        }

        void NoteActive(IntPtr h)
        {
            uint bp;
            Native.GetWindowThreadProcessId(h, out bp);
            foreach (Pet b in Pets)
                if (b.Pids.Contains((int)bp) && !IsPanelWin(h))
                {
                    petOrder.Remove(b.Id);
                    petOrder.Insert(0, b.Id);
                }
            Pet p = PanelOwner(h);
            if (p != null) { activePanel = h; lastPanel = p.Id; return; }
            if (activePanel != IntPtr.Zero) panelLeftAt = DateTime.Now;
            activePanel = IntPtr.Zero;
        }

        IntPtr FindPanel(out Pet owner)
        {
            IntPtr found = IntPtr.Zero;
            Pet who = null;
            Native.EnumWindows(delegate(IntPtr h, IntPtr l)
            {
                Pet p = PanelOwner(h);
                if (p == null) return true;
                found = h;
                who = p;
                return false;
            }, IntPtr.Zero);
            owner = who;
            return found;
        }

        public void TrayClick() { ShowPanel(true, false); }

        public void ShowPanel(bool toggle, bool hubPage)
        {
            if (Dry) return;
            notBefore = DateTime.MinValue;
            Pet owner;
            IntPtr panel = FindPanel(out owner);
            if (panel != IntPtr.Zero && !hubPage)
            {
                if (toggle && (panel == activePanel || (DateTime.Now - panelLeftAt).TotalMilliseconds < 600)) Send(owner, "panel_hide");
                else
                {
                    foreach (int pid in owner.Pids) Native.AllowSetForegroundWindow(pid);
                    Native.SetForegroundWindow(panel);
                }
                return;
            }
            Pet t = null;
            if (panel != IntPtr.Zero) t = owner;
            if (t == null) foreach (Pet p in Pets) if (p.Running && p.Id == lastPanel) t = p;
            if (t == null) foreach (Pet p in Pets) if (p.Running) { t = p; break; }
            if (t != null)
            {
                foreach (int pid in t.Pids) Native.AllowSetForegroundWindow(pid);
                Send(t, hubPage ? "panel hub" : "panel");
                return;
            }
            foreach (Pet p in Pets)
                if (p.Busy == "opening")
                {
                    if (startQ.Contains(p)) p.PanelBoot = true;
                    else if (!p.CloseWhenUp) p.PanelMsg = hubPage ? "panel hub" : "panel";
                    return;
                }
            Pet c = null;
            foreach (Pet p in Pets) if (p.Id == lastPanel) c = p;
            if (c == null && Pets.Count > 0) c = Pets[0];
            if (c == null) return;
            c.PanelBoot = true;
            Open(c, true);
        }

        void Send(Pet p, string msg)
        {
            int port = p.Port;
            string id = p.Id;
            ThreadPool.QueueUserWorkItem(delegate { Knock(port, id, msg); });
        }

        public void HubPage() { ShowPanel(false, true); }

        public static void SetAutoStart(bool on)
        {
            using (RegistryKey k = Registry.CurrentUser.CreateSubKey(RUN_KEY))
            {
                if (on) k.SetValue(RUN_NAME, "\"" + HubExe() + "\" --tray");
                else k.DeleteValue(RUN_NAME, false);
                foreach (string o in RUN_NAMES_OLD) k.DeleteValue(o, false);
            }
        }

        public void RestartAll() { RestartAll(false); }

        public void RestartAll(bool panelBack)
        {
            Pet owner = null;
            if (panelBack)
                try { FindPanel(out owner); } catch { owner = null; }
            foreach (Pet p in Pets)
                if (p.Running && p.Busy == "")
                {
                    restartIds.Add(p.Id);
                    if (owner != null && p == owner) p.PanelBoot = true;
                    Close(p, false);
                }
        }

        public void Open(Pet p, bool remember)
        {
            if (Dry || Quitting) return;
            if (p.Busy == "opening" && p.CloseWhenUp)
            {
                p.CloseWhenUp = false;
                if (remember && !p.WantOn) { p.WantOn = true; SaveState(); }
                Refresh();
                return;
            }
            if (p.Running || p.Busy != "") return;
            p.Note = "";
            if (!File.Exists(Godot)) { p.Note = "没找到 Godot（pets.ini 里 godot =）"; Refresh(); return; }
            if (!Directory.Exists(p.Dir)) { p.Note = "没找到工程目录"; Refresh(); return; }
            p.Busy = "opening";
            p.BusySince = DateTime.Now;
            if (remember && !p.WantOn) { p.WantOn = true; SaveState(); }
            if (remember) notBefore = DateTime.MinValue;
            if (remember && HideAll) SetHide(false);
            if (!startQ.Contains(p)) startQ.Add(p);
            startQ.Sort(delegate(Pet x, Pet y) { return Pets.IndexOf(x).CompareTo(Pets.IndexOf(y)); });
            Perf = ReadPerfFile();
            PumpStart();
            Refresh();
        }

        void PumpStart()
        {
            int gap = Perf == "quality" ? 300 : Perf == "low" ? 1200 : 600;
            DateTime now = DateTime.Now;
            if (waitPet != null)
            {
                bool gone = waitPet.Busy != "opening" && !waitPet.Running;
                if (waitOk == waitGen || gone || (now - waitSince).TotalSeconds > 15)
                {
                    if (waitPet.PanelMsg != "" && waitPet.Running && !waitPet.CloseWhenUp && waitPet.Busy == "")
                    {
                        foreach (int pid in waitPet.Pids) Native.AllowSetForegroundWindow(pid);
                        Send(waitPet, waitPet.PanelMsg);
                    }
                    waitPet.PanelMsg = "";
                    waitPet = null;
                    lastStart = now;
                }
                else if ((now - lastAsk).TotalMilliseconds > 400 && Interlocked.CompareExchange(ref asking, 1, 0) == 0)
                {
                    lastAsk = now;
                    int port = waitPet.Port, gen = waitGen;
                    string id = waitPet.Id;
                    ThreadPool.QueueUserWorkItem(delegate
                    {
                        try { if (AskReady(port, id)) Interlocked.Exchange(ref waitOk, gen); }
                        finally { Interlocked.Exchange(ref asking, 0); }
                    });
                }
            }
            while (waitPet == null && startQ.Count > 0 && now >= notBefore && (now - lastStart).TotalMilliseconds >= gap)
            {
                Pet p = startQ[0];
                startQ.RemoveAt(0);
                if (p.Busy != "opening" || p.Running) continue;
                StartOne(p);
                lastStart = now;
                if (p.Busy == "opening")
                {
                    waitPet = p;
                    waitSince = now;
                    waitGen++;
                    lastAsk = now;
                }
            }
            if (startQ.Count == 0 && waitPet == null)
            {
                if (startTimer != null) startTimer.Stop();
                return;
            }
            if (startTimer == null)
            {
                startTimer = new System.Windows.Forms.Timer();
                startTimer.Interval = 100;
                startTimer.Tick += delegate { try { PumpStart(); } catch { } };
            }
            startTimer.Start();
        }

        public static bool AskReady(int port, string id)
        {
            try
            {
                using (TcpClient c = new TcpClient())
                {
                    IAsyncResult ar = c.BeginConnect("127.0.0.1", port, null, null);
                    if (!ar.AsyncWaitHandle.WaitOne(300)) return false;
                    c.EndConnect(ar);
                    NetworkStream s = c.GetStream();
                    s.ReadTimeout = 700;
                    byte[] b = Encoding.UTF8.GetBytes("PET?" + id + " ask {\"where\":1}\n");
                    s.Write(b, 0, b.Length);
                    byte[] buf = new byte[256];
                    int n = s.Read(buf, 0, buf.Length);
                    return n > 0 && Encoding.UTF8.GetString(buf, 0, n).StartsWith("PET!" + id);
                }
            }
            catch { return false; }
        }

        public void TakeOpenRequests()
        {
            string f = Path.Combine(Home, "hub_open.req"), g = f + ".take";
            string[] ids;
            try
            {
                if (!File.Exists(g)) File.Move(f, g);
                ids = File.ReadAllLines(g, Encoding.UTF8);
                File.Delete(g);
            }
            catch { return; }
            foreach (string raw in ids)
            {
                string id = raw.Trim();
                if (id == "!exit") { ExitAll(); return; }
                if (id == "!restart") { RestartAll(true); continue; }
                if (id.StartsWith("!hide ")) { string v = id.Substring(6).Trim(); SetHide(v == "toggle" ? !HideAll : v == "on"); continue; }
                foreach (Pet p in Pets) if (p.Id == id) Open(p, true);
            }
        }

        void StartOne(Pet p)
        {
            try
            {
                string a = "--path \"" + p.Dir + "\"";
                if (p.PanelBoot) { a += " -- --panel=hub"; p.PanelBoot = false; }
                ProcessStartInfo si = new ProcessStartInfo(Godot, a);
                si.WorkingDirectory = p.Dir;
                si.UseShellExecute = false;
                Process.Start(si).Dispose();
                p.BusySince = DateTime.Now;
            }
            catch (Exception e) { p.Busy = ""; p.Note = "没打开：" + e.Message; FailTip(p); }
            Refresh();
        }

        public void Close(Pet p, bool remember)
        {
            if (remember) restartIds.Remove(p.Id);
            if (startQ.Remove(p))
            {
                p.Busy = "";
                if (remember && p.WantOn) { p.WantOn = false; SaveState(); }
                Refresh();
                return;
            }
            if (!Dry && p.Busy == "opening" && !p.Running)
            {
                p.CloseWhenUp = true;
                if (remember && p.WantOn) { p.WantOn = false; SaveState(); }
                Refresh();
                return;
            }
            if (Dry || !p.Running || p.Busy == "closing") return;
            p.Busy = "closing";
            p.BusySince = DateTime.Now;
            p.SentClose = false;
            p.Note = "";
            p.ClosePids = new Dictionary<int, DateTime>();
            foreach (int pid in p.Pids) p.ClosePids[pid] = StartOf(pid);
            if (remember && p.WantOn) { p.WantOn = false; SaveState(); }
            int port = p.Port;
            string id = p.Id;
            Dictionary<int, DateTime> olds = new Dictionary<int, DateTime>(p.ClosePids);
            ThreadPool.QueueUserWorkItem(delegate
            {
                for (int i = 0; i < 12; i++)
                {
                    bool alive = false;
                    foreach (KeyValuePair<int, DateTime> kv in olds) if (SameProc(kv.Key, kv.Value)) alive = true;
                    if (!alive || Knock(port, id, "bye") == "same") return;
                    Thread.Sleep(500);
                }
            });
            Refresh();
        }

        public void Call(Pet p)
        {
            if (Dry || !p.Running) return;
            int port = p.Port;
            string id = p.Id;
            ThreadPool.QueueUserWorkItem(delegate { Knock(port, id, "hello"); });
        }

        public void OpenAll() { foreach (Pet p in Pets) Open(p, true); }
        public void CloseAll() { foreach (Pet p in Pets) Close(p, true); }

        public static string Knock(int port, string id, string msg)
        {
            try
            {
                using (TcpClient c = new TcpClient())
                {
                    IAsyncResult ar = c.BeginConnect("127.0.0.1", port, null, null);
                    if (!ar.AsyncWaitHandle.WaitOne(800)) return "none";
                    c.EndConnect(ar);
                    NetworkStream s = c.GetStream();
                    s.ReadTimeout = 2000;
                    byte[] b = Encoding.UTF8.GetBytes("PET?" + id + " " + msg + "\n");
                    s.Write(b, 0, b.Length);
                    MemoryStream got = new MemoryStream();
                    byte[] buf = new byte[256];
                    DateTime t0 = DateTime.Now;
                    while (got.Length < 4096)
                    {
                        int n = s.Read(buf, 0, buf.Length);
                        if (n <= 0) break;
                        got.Write(buf, 0, n);
                        if (Array.IndexOf(buf, (byte)'\n', 0, n) >= 0) break;
                        int left = 2000 - (int)(DateTime.Now - t0).TotalMilliseconds;
                        if (left <= 0) break;
                        s.ReadTimeout = left;
                    }
                    return Encoding.UTF8.GetString(got.ToArray()).Trim() == "PET!" + id ? "same" : "other";
                }
            }
            catch { return "none"; }
        }

        public string Summary()
        {
            if (Error != "") return Error;
            if (Pets.Count == 0) return "pets.ini 里还没有桌宠";
            List<string> on = new List<string>(), off = new List<string>();
            foreach (Pet p in Pets) (p.Running ? on : off).Add(p.Name);
            if (off.Count == 0) return string.Join("、", on.ToArray()) + (on.Count > 1 ? "都在桌面上" : "在桌面上");
            if (on.Count == 0) return Pets.Count > 1 ? "都没开" : "没开";
            return string.Join("、", on.ToArray()) + "在桌面上，" + string.Join("、", off.ToArray()) + "没开";
        }

        void BuildTrayMenu()
        {
            trayMenu.Items.Clear();
            ToolStripMenuItem pan = new ToolStripMenuItem("打开面板", null, delegate { TrayClick(); });
            pan.Font = new Font(trayMenu.Font, FontStyle.Bold);
            trayMenu.Items.Add(pan);
            trayMenu.Items.Add(new ToolStripSeparator());
            foreach (Pet p0 in Pets)
            {
                Pet p = p0;
                ToolStripMenuItem it = new ToolStripMenuItem(p.Role != "" ? p.Name + "（" + p.Role + "）" : p.Name);
                it.Image = p.Running ? p.AvatarSmall : p.AvatarOff;
                bool failed = p.Note != "" && !p.Running && p.Busy == "";
                it.ShortcutKeyDisplayString = p.Busy == "opening" ? "正在打开" : p.Busy == "closing" ? "正在关" : p.Running ? "开着" : failed ? "没打开" : "没开";
                it.ToolTipText = p.Running ? "点一下关掉" : failed ? p.Note : "点一下打开";
                it.Click += delegate { if ((p.Running || p.Busy == "opening") && !p.CloseWhenUp) Close(p, true); else Open(p, true); };
                trayMenu.Items.Add(it);
            }
            trayMenu.Items.Add(new ToolStripSeparator());
            ToolStripMenuItem hide = new ToolStripMenuItem(HideAll ? "全部回来" : "全部藏起来", null, delegate { SetHide(!HideAll); });
            hide.Checked = HideAll;
            hide.ToolTipText = "开会、投屏时用：她们不关、也不重开，再点一下就回来";
            trayMenu.Items.Add(hide);
            ToolStripMenuItem set = new ToolStripMenuItem("设置");
            trayMenu.Items.Add(set);
            ToolStripMenuItem lay = new ToolStripMenuItem("桌宠在哪一层：" + PrioLabel(Prio));
            string[][] opts = { new string[] { "front", "最前（盖住别的置顶小窗）" }, new string[] { "top", "置顶（盖住普通窗口）" }, new string[] { "yield", "让路（跟普通窗口一样）" } };
            foreach (string[] o0 in opts)
            {
                string[] o = o0;
                ToolStripMenuItem li = new ToolStripMenuItem(o[1], null, delegate { SetPrio(o[0]); });
                li.Checked = Prio == o[0];
                lay.DropDownItems.Add(li);
            }
            lay.DropDownItems.Add(new ToolStripSeparator());
            ToolStripMenuItem tip = new ToolStripMenuItem("任务栏、开始菜单永远在桌宠上面；全屏的那块屏上桌宠先躲起来");
            tip.Enabled = false;
            lay.DropDownItems.Add(tip);
            set.DropDownItems.Add(lay);
            Perf = ReadPerfFile();
            ToolStripMenuItem perfMenu = new ToolStripMenuItem("性能：" + PerfLabel(Perf));
            string[][] popts = { new string[] { "quality", "高性能（多占 CPU、显存，反应更快）" }, new string[] { "balanced", "均衡（默认）" }, new string[] { "low", "省电（少占，偶尔慢半拍）" } };
            foreach (string[] o0 in popts)
            {
                string[] o = o0;
                ToolStripMenuItem pi = new ToolStripMenuItem(o[1], null, delegate { SetPerf(o[0]); });
                pi.Checked = Perf == o[0];
                perfMenu.DropDownItems.Add(pi);
            }
            perfMenu.DropDownItems.Add(new ToolStripSeparator());
            ToolStripMenuItem ptip = new ToolStripMenuItem("三只一起；图不变，只管后台占 CPU、显存的激进程度；两秒内跟上，不用重开");
            ptip.Enabled = false;
            perfMenu.DropDownItems.Add(ptip);
            set.DropDownItems.Add(perfMenu);
            int fpsNow = ReadFpsFile();
            ToolStripMenuItem fpsMenu = new ToolStripMenuItem("动作帧数：" + fpsNow);
            string[][] fopts = { new string[] { "15", "15（默认，最省）" }, new string[] { "30", "30（顺一倍，显存约两倍）" }, new string[] { "60", "60（最顺，显存约四倍）" } };
            foreach (string[] o0 in fopts)
            {
                string[] o = o0;
                ToolStripMenuItem fi = new ToolStripMenuItem(o[1], null, delegate { SetFps(int.Parse(o[0])); });
                fi.Checked = fpsNow.ToString() == o[0];
                fpsMenu.DropDownItems.Add(fi);
            }
            fpsMenu.DropDownItems.Add(new ToolStripSeparator());
            ToolStripMenuItem ftip = new ToolStripMenuItem("三只一起；换一套图，开着的几只重开一遍");
            ftip.Enabled = false;
            fpsMenu.DropDownItems.Add(ftip);
            set.DropDownItems.Add(fpsMenu);
            set.DropDownItems.Add(new ToolStripSeparator());
            ToolStripMenuItem auto = new ToolStripMenuItem("开机自动打开", null, delegate { AutoStart = !AutoStart; });
            auto.Checked = AutoStart;
            set.DropDownItems.Add(auto);
            ToolStripMenuItem again = new ToolStripMenuItem("重新开一遍", null, delegate { RestartAll(); });
            again.ToolTipText = "开着的几只关掉再开（换了图、更新以后用）";
            set.DropDownItems.Add(again);
            trayMenu.Items.Add(new ToolStripSeparator());
            ToolStripMenuItem quit = new ToolStripMenuItem("退出", null, delegate { ExitAll(); });
            quit.ToolTipText = "DeskDorm 和桌宠都关掉；下次打开 DeskDorm，这回开着的几只会回来";
            trayMenu.Items.Add(quit);
        }

        public void Refresh()
        {
            if (Form != null) Form.Invalidate();
            if (tray == null) return;
            List<string> bits = new List<string>();
            foreach (Pet p in Pets) bits.Add(p.Name + (p.Running ? "开着" : "没开"));
            string t = "DeskDorm" + (HideAll ? "（藏起来了）" : "") + "\n" + string.Join(" · ", bits.ToArray());
            tray.Text = t.Length > 63 ? t.Substring(0, 63) : t;
        }

        void FailTip(Pet p)
        {
            if (Dry || tray == null) return;
            string why = p.Note.StartsWith("没打开：") ? p.Note.Substring(4) : "等了 30 秒她还没出来。";
            try { tray.ShowBalloonTip(6000, p.Name + "没打开", why + "\n再点一次托盘菜单里她那一项试试。", ToolTipIcon.Warning); } catch { }
        }

        public void TipOnce()
        {
            if (tipShown || tray == null) return;
            tipShown = true;
            SaveState();
            tray.ShowBalloonTip(4000, "DeskDorm 还在", "收到右下角托盘里了，点这个图标再打开。", ToolTipIcon.None);
        }

        public void ExitAll()
        {
            if (Quitting) return;
            Quitting = true;
            Ending = true;
            restartIds.Clear();
            foreach (Pet p in startQ) if (p.Busy == "opening") p.Busy = "";
            startQ.Clear();
            foreach (Pet p in Pets)
                if (p.Running) Close(p, false);
                else if (p.Busy == "opening") p.CloseWhenUp = true;

            SaveState();
            Form.Hide();
            tray.Text = "DeskDorm\n正在关…";
            DateTime t0 = DateTime.Now;
            System.Windows.Forms.Timer w = new System.Windows.Forms.Timer();
            w.Interval = 300;
            w.Tick += delegate
            {
                bool any = false;
                foreach (Pet p in Pets) if (p.Running || (p.Busy == "opening" && p.CloseWhenUp)) any = true;
                if (any && (DateTime.Now - t0).TotalSeconds < 20) return;
                w.Stop();
                if (scanTimer != null) scanTimer.Dispose();
                tray.Visible = false;
                try { Native.DeregisterShellHookWindow(Form.Handle); } catch { }
                SaveState();
                ExitThread();
            };
            w.Start();
        }
    }

    class HubForm : Form
    {
        public static float S = 1f;
        public static int X(float v) { return (int)Math.Round(v * S); }

        static readonly Color BG = Color.FromArgb(0xf6, 0xf3, 0xf0);
        static readonly Color CARD = Color.White;
        static readonly Color INK = Color.FromArgb(0x2c, 0x28, 0x31);
        static readonly Color MUTED = Color.FromArgb(0x8e, 0x87, 0x93);
        static readonly Color LINE = Color.FromArgb(0xe5, 0xdf, 0xe2);
        static readonly Color ON = Color.FromArgb(0x3f, 0xae, 0x6a);
        static readonly Color OFF = Color.FromArgb(0xc8, 0xc3, 0xcb);
        static readonly Color ACCENT = Color.FromArgb(0x4d, 0x46, 0x5c);
        static readonly Color ERR = Color.FromArgb(0xc8, 0x4b, 0x4b);
        const float W = 460;
        const TextFormatFlags TF = TextFormatFlags.NoPadding | TextFormatFlags.SingleLine;

        class Btn
        {
            public string Key = "";
            public RectangleF R;
            public string Text = "";
            public int Kind;
            public Color Tint;
            public bool On;
            public Action Click;
        }

        readonly Hub hub;
        readonly Font fTitle, fName, fTag, fText, fBtn, fBtnBold;
        readonly List<Btn> btns = new List<Btn>();
        string hoverKey = "", pressKey = "";
        uint shellMsg;
        DateTime lastDeactivate = DateTime.MinValue;

        public HubForm(Hub h)
        {
            hub = h;
            Text = "DeskDorm";
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.Manual;
            BackColor = BG;
            AutoScaleMode = AutoScaleMode.None;
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            const string fam = "Microsoft YaHei UI";
            fTitle = new Font(fam, 15f, FontStyle.Bold);
            fName = new Font(fam, 13f, FontStyle.Bold);
            fTag = new Font(fam, 8.5f);
            fText = new Font(fam, 9f);
            fBtn = new Font(fam, 9f);
            fBtnBold = new Font(fam, 9f, FontStyle.Bold);
            ClientSize = new Size(X(W), X(ContentHeight()));
        }

        int ContentHeight() { return 84 + Math.Max(1, hub.Pets.Count) * 112 + 66; }

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);
            if (hub.Dry) return;
            try
            {
                int c = BG.R | (BG.G << 8) | (BG.B << 16);
                Native.DwmSetWindowAttribute(Handle, 35, ref c, 4);
                int t = INK.R | (INK.G << 8) | (INK.B << 16);
                Native.DwmSetWindowAttribute(Handle, 36, ref t, 4);
            }
            catch { }
            shellMsg = Native.RegisterWindowMessage("SHELLHOOK");
            Native.RegisterShellHookWindow(Handle);
        }

        protected override void WndProc(ref Message m)
        {
            if (shellMsg != 0 && m.Msg == (int)shellMsg)
                try { hub.OnShell(m.WParam.ToInt32() & 0x7FFF, m.LParam); } catch { }
            base.WndProc(ref m);
        }

        public void ShowNear()
        {
            if (!Visible)
            {
                Rectangle wa = Screen.PrimaryScreen.WorkingArea;
                Location = new Point(wa.Right - Width - X(16), wa.Bottom - Height - X(16));
                Show();
            }
            if (WindowState == FormWindowState.Minimized) WindowState = FormWindowState.Normal;
            Activate();
        }

        public void Toggle()
        {
            if (Visible && WindowState != FormWindowState.Minimized && (DateTime.Now - lastDeactivate).TotalMilliseconds < 400) Hide();
            else ShowNear();
        }

        protected override void OnDeactivate(EventArgs e) { base.OnDeactivate(e); lastDeactivate = DateTime.Now; }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            if (e.CloseReason == CloseReason.UserClosing && !hub.Quitting)
            {
                e.Cancel = true;
                Hide();
                hub.TipOnce();
                return;
            }
            base.OnFormClosing(e);
        }

        protected override void OnPaint(PaintEventArgs e) { Draw(e.Graphics); }

        public void Draw(Graphics g)
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.Clear(BG);
            btns.Clear();
            TextRenderer.DrawText(g, "桌宠", fTitle, new Point(X(22), X(16)), INK, BG, TF);
            TextRenderer.DrawText(g, hub.Summary(), fText, new Point(X(24), X(52)), hub.Error != "" ? ERR : MUTED, BG, TF);
            float y = 84;
            foreach (Pet p in hub.Pets)
            {
                DrawCard(g, p, 16, y, W - 32, 100);
                y += 112;
            }
            if (hub.Pets.Count == 0) y += 112;
            DrawFooter(g, y + 2);
            foreach (Btn b in btns) DrawBtn(g, b);
        }

        static RectangleF R(float x, float y, float w, float h) { return new RectangleF(X(x), X(y), X(w), X(h)); }

        static GraphicsPath Round(RectangleF r, float rad)
        {
            GraphicsPath p = new GraphicsPath();
            float d = Math.Min(rad * 2, Math.Min(r.Width, r.Height));
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
            return p;
        }

        static Color Mix(Color a, Color b, float t)
        {
            return Color.FromArgb((int)(a.R + (b.R - a.R) * t), (int)(a.G + (b.G - a.G) * t), (int)(a.B + (b.B - a.B) * t));
        }

        Btn Add(string key, RectangleF r, string text, int kind, Color tint, Action click)
        {
            Btn b = new Btn();
            b.Key = key; b.R = r; b.Text = text; b.Kind = kind; b.Tint = tint; b.Click = click;
            btns.Add(b);
            return b;
        }

        void DrawCard(Graphics g, Pet p, float x, float y, float w, float h)
        {
            RectangleF r = R(x, y, w, h);
            for (int i = 2; i >= 1; i--)
                using (GraphicsPath sp = Round(new RectangleF(r.X, r.Y + X(i), r.Width, r.Height), X(16)))
                using (SolidBrush sb = new SolidBrush(Color.FromArgb(i == 1 ? 12 : 7, 60, 40, 50)))
                    g.FillPath(sb, sp);
            using (GraphicsPath path = Round(r, X(16)))
            {
                using (SolidBrush b = new SolidBrush(CARD)) g.FillPath(b, path);
                using (Pen pen = new Pen(p.Running ? Color.FromArgb(80, p.Tint) : LINE, Math.Max(1f, S))) g.DrawPath(pen, path);
            }
            float ax = x + 18, ay = y + (h - 64) / 2;
            Image av = p.Running ? p.Avatar : p.AvatarOff;
            if (av != null) g.DrawImage(av, X(ax), X(ay), X(64), X(64));
            Pet pp = p;
            Add("av:" + p.Id, R(ax, ay, 64, 64), "", 9, p.Tint, delegate { if (pp.Running) hub.Call(pp); else hub.Open(pp, true); });

            int tx = X(x + 98), ny = X(y + 20);
            TextRenderer.DrawText(g, p.Name, fName, new Point(tx, ny), INK, CARD, TF);
            Size ns = TextRenderer.MeasureText(g, p.Name, fName, Size.Empty, TF);
            if (p.Role != "")
            {
                Size ts = TextRenderer.MeasureText(g, p.Role, fTag, Size.Empty, TF);
                RectangleF tr = new RectangleF(tx + ns.Width + X(8), ny + (ns.Height - ts.Height - X(5)) / 2f + X(1), ts.Width + X(14), ts.Height + X(5));
                Color tagBg = Mix(CARD, p.Tint, 0.12f);
                using (GraphicsPath tp = Round(tr, tr.Height / 2))
                using (SolidBrush tb = new SolidBrush(tagBg)) g.FillPath(tb, tp);
                TextRenderer.DrawText(g, p.Role, fTag, Rectangle.Round(tr), Mix(p.Tint, INK, 0.25f), tagBg,
                                      TF | TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
            }

            string st;
            Color dot;
            if (p.Busy == "opening") { st = "正在打开…"; dot = p.Tint; }
            else if (p.Busy == "closing") { st = "在跟你道别，马上关…"; dot = p.Tint; }
            else if (p.Running) { st = p.Stay ? "在桌面上 · 待着别动" : "在桌面上 · 到处走走"; dot = ON; }
            else { st = p.Note != "" ? p.Note : "没开"; dot = OFF; }
            int sy = X(y + 60);
            Size ss = TextRenderer.MeasureText(g, st, fText, Size.Empty, TF);
            float dd = X(8);
            using (SolidBrush db = new SolidBrush(dot)) g.FillEllipse(db, tx + X(1), sy + (ss.Height - dd) / 2f, dd, dd);
            TextRenderer.DrawText(g, st, fText, new Point(tx + X(15), sy), p.Note != "" && !p.Running ? ERR : MUTED, CARD, TF);

            float bx = x + w - 18, by = y + (h - 32) / 2;
            if (p.Busy != "") return;
            if (p.Running)
            {
                Add("close:" + p.Id, R(bx - 60, by, 60, 32), "关掉", 1, p.Tint, delegate { hub.Close(pp, true); });
                Add("call:" + p.Id, R(bx - 60 - 8 - 90, by, 90, 32), "叫她一声", 0, p.Tint, delegate { hub.Call(pp); });
            }
            else Add("open:" + p.Id, R(bx - 76, by, 76, 32), "打开", 0, p.Tint, delegate { hub.Open(pp, true); });
        }

        void DrawFooter(Graphics g, float y)
        {
            using (Pen pen = new Pen(LINE, Math.Max(1f, S))) g.DrawLine(pen, X(18), X(y), X(W - 18), X(y));
            float cy = y + 32;
            Action toggle = delegate { hub.AutoStart = !hub.AutoStart; };
            Btn sw = Add("auto", R(22, cy - 10, 36, 20), "", 3, ACCENT, toggle);
            sw.On = hub.AutoStart;
            string lab = "开机自动打开";
            Size ls = TextRenderer.MeasureText(g, lab, fText, Size.Empty, TF);
            int lx = X(66), ly = X(cy) - ls.Height / 2;
            TextRenderer.DrawText(g, lab, fText, new Point(lx, ly), INK, BG, TF);
            Add("auto2", new RectangleF(lx - X(4), ly - X(6), ls.Width + X(8), ls.Height + X(12)), "", 9, ACCENT, toggle);
            Add("closeall", R(W - 18 - 84, cy - 16, 84, 32), "全部关掉", 2, ACCENT, delegate { hub.CloseAll(); });
            Add("openall", R(W - 18 - 84 - 8 - 84, cy - 16, 84, 32), "全部打开", 2, ACCENT, delegate { hub.OpenAll(); });
        }

        void DrawBtn(Graphics g, Btn b)
        {
            if (b.Kind == 9) return;
            bool hov = b.Key == hoverKey, prs = b.Key == pressKey && hov;
            RectangleF r = b.R;
            if (b.Kind == 3)
            {
                Color fill = b.On ? b.Tint : OFF;
                if (hov) fill = Mix(fill, Color.Black, 0.08f);
                using (GraphicsPath p = Round(r, r.Height / 2))
                using (SolidBrush sb = new SolidBrush(fill)) g.FillPath(sb, p);
                float k = r.Height - X(4);
                float kx = b.On ? r.Right - X(2) - k : r.X + X(2);
                using (SolidBrush kb = new SolidBrush(Color.White)) g.FillEllipse(kb, kx, r.Y + X(2), k, k);
                return;
            }
            Color under = b.Kind == 2 ? BG : CARD;
            Color face, edge, ink;
            if (b.Kind == 0)
            {
                face = prs ? Mix(b.Tint, Color.Black, 0.12f) : hov ? Mix(b.Tint, Color.White, 0.12f) : b.Tint;
                edge = face;
                ink = Color.White;
            }
            else
            {
                face = prs ? Mix(under, b.Tint, 0.16f) : hov ? Mix(under, b.Tint, 0.08f) : under;
                edge = b.Kind == 1 ? Mix(under, b.Tint, 0.45f) : Mix(under, b.Tint, 0.28f);
                ink = b.Kind == 1 ? Mix(b.Tint, INK, 0.2f) : INK;
            }
            using (GraphicsPath p = Round(r, r.Height / 2))
            {
                using (SolidBrush sb = new SolidBrush(face)) g.FillPath(sb, p);
                using (Pen pen = new Pen(edge, Math.Max(1f, S))) g.DrawPath(pen, p);
            }
            TextRenderer.DrawText(g, b.Text, b.Kind == 0 ? fBtnBold : fBtn, Rectangle.Round(r), ink, face,
                                  TF | TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }

        Btn Hit(Point pt)
        {
            for (int i = btns.Count - 1; i >= 0; i--) if (btns[i].R.Contains(pt)) return btns[i];
            return null;
        }

        protected override void OnMouseMove(MouseEventArgs e)
        {
            base.OnMouseMove(e);
            Btn b = Hit(e.Location);
            string k = b == null ? "" : b.Key;
            if (k == hoverKey) return;
            hoverKey = k;
            Cursor = b != null ? Cursors.Hand : Cursors.Default;
            Invalidate();
        }

        protected override void OnMouseLeave(EventArgs e)
        {
            base.OnMouseLeave(e);
            if (hoverKey == "") return;
            hoverKey = "";
            Cursor = Cursors.Default;
            Invalidate();
        }

        protected override void OnMouseDown(MouseEventArgs e)
        {
            base.OnMouseDown(e);
            if (e.Button != MouseButtons.Left) return;
            Btn b = Hit(e.Location);
            pressKey = b == null ? "" : b.Key;
            Invalidate();
        }

        protected override void OnMouseUp(MouseEventArgs e)
        {
            base.OnMouseUp(e);
            Btn b = Hit(e.Location);
            string pk = pressKey;
            pressKey = "";
            Invalidate();
            if (b != null && b.Key == pk && e.Button == MouseButtons.Left) b.Click();
        }
    }

    static class Program
    {
        [STAThread]
        static int Main(string[] args)
        {
            try { Native.SetProcessDPIAware(); } catch { }
            using (Graphics g = Graphics.FromHwnd(IntPtr.Zero)) HubForm.S = g.DpiX / 96f;
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            int si = Array.IndexOf(args, "--snapshot");
            if (si >= 0) return Snapshot(args, si + 1 < args.Length ? args[si + 1] : Path.Combine(Hub.Home, "snapshot.png"));
            if (Array.IndexOf(args, "--selftest") >= 0) return SelfTest();
            int ai = Array.IndexOf(args, "--autostart");
            if (ai >= 0 && ai + 1 < args.Length)
            {
                try { Hub.SetAutoStart(args[ai + 1] == "on"); return 0; } catch { return 1; }
            }
            int pi = Array.IndexOf(args, "--priority");
            if (pi >= 0 && pi + 1 < args.Length)
            {
                string v = args[pi + 1];
                if (v != "front" && v != "top" && v != "yield") return 2;
                try { Hub.WritePrioFile(v); return 0; } catch { return 1; }
            }
            int fi2 = Array.IndexOf(args, "--perf");
            if (fi2 >= 0 && fi2 + 1 < args.Length)
            {
                string v = args[fi2 + 1];
                if (v != "quality" && v != "balanced" && v != "low") return 2;
                try { Hub.WritePerfFile(v); return 0; } catch { return 1; }
            }
            int fpi = Array.IndexOf(args, "--fps");
            if (fpi >= 0 && fpi + 1 < args.Length)
            {
                int v;
                if (!int.TryParse(args[fpi + 1], out v) || (v != 15 && v != 30 && v != 60)) return 2;
                if (v == Hub.ReadFpsFile()) return 0;
                try { Hub.WriteFpsFile(v); } catch { return 1; }
                try
                {
                    using (EventWaitHandle ev = EventWaitHandle.OpenExisting(@"Local\DeskDorm.Open"))
                    {
                        AppendReq("!restart\n");
                        ev.Set();
                    }
                }
                catch { }
                return 0;
            }
            if (Array.IndexOf(args, "--layers") >= 0)
            {
                Hub lh = new Hub(new string[0], true);
                lh.ApplyScan(lh.ScanCore());
                File.WriteAllText(Path.Combine(Hub.Home, "hub_layers.log"), lh.LayerReport() + lh.FsReport(), new UTF8Encoding(false));
                return 0;
            }
            int hi = Array.IndexOf(args, "--hide");
            if (hi >= 0 && hi + 1 < args.Length)
            {
                string v = args[hi + 1];
                if (v != "on" && v != "off" && v != "toggle") return 2;
                try
                {
                    using (EventWaitHandle ev = EventWaitHandle.OpenExisting(@"Local\DeskDorm.Open"))
                    {
                        AppendReq("!hide " + v + "\n");
                        ev.Set();
                        return 0;
                    }
                }
                catch { return 1; }
            }
            if (Array.IndexOf(args, "--exit") >= 0)
            {
                try
                {
                    using (EventWaitHandle ev = EventWaitHandle.OpenExisting(@"Local\DeskDorm.Open"))
                    {
                        AppendReq("!exit\n");
                        ev.Set();
                        return 0;
                    }
                }
                catch { }
                Hub eh = new Hub(new string[0], true);
                foreach (Pet p in eh.Pets) Hub.Knock(Hub.PortFor(p.Id), p.Id, "bye");
                return 0;
            }
            int oi = Array.IndexOf(args, "--open");
            if (oi >= 0) return OpenRequest(args, oi);
            int ri = Array.IndexOf(args, "--ready");
            if (ri >= 0 && ri + 1 < args.Length)
            {
                bool ok = Hub.AskReady(Hub.PortFor(args[ri + 1]), args[ri + 1]);
                File.WriteAllText(Path.Combine(Hub.Home, "hub_knock.log"), ok ? "ready" : "no", new UTF8Encoding(false));
                return ok ? 0 : 1;
            }
            int ki = Array.IndexOf(args, "--knock");
            if (ki >= 0 && ki + 2 < args.Length)
            {
                string got = Hub.Knock(Hub.PortFor(args[ki + 1]), args[ki + 1], args[ki + 2]);
                File.WriteAllText(Path.Combine(Hub.Home, "hub_knock.log"), got, new UTF8Encoding(false));
                return got == "same" ? 0 : 1;
            }

            bool fresh;
            using (Mutex mx = new Mutex(true, @"Local\DeskDorm", out fresh))
            {
                if (!fresh)
                {
                    try { EventWaitHandle.OpenExisting(@"Local\DeskDorm.Show").Set(); } catch { }
                    return 0;
                }
                EventWaitHandle show = new EventWaitHandle(false, EventResetMode.AutoReset, @"Local\DeskDorm.Show");
                EventWaitHandle openEv = new EventWaitHandle(false, EventResetMode.AutoReset, @"Local\DeskDorm.Open");
                Hub hub = new Hub(args, false);
                Thread to = new Thread(delegate()
                {
                    while (openEv.WaitOne())
                        try { hub.Form.BeginInvoke(new Action(hub.TakeOpenRequests)); } catch { return; }
                });
                to.IsBackground = true;
                to.Start();
                Thread t = new Thread(delegate()
                {
                    while (show.WaitOne())
                        try { hub.Form.BeginInvoke(new Action(delegate { hub.ShowPanel(false, false); })); } catch { return; }
                });
                t.IsBackground = true;
                t.Start();
                Application.Run(hub);
                GC.KeepAlive(mx);
            }
            return 0;
        }

        static void AppendReq(string text)
        {
            for (int i = 0; ; i++)
                try { File.AppendAllText(Path.Combine(Hub.Home, "hub_open.req"), text, new UTF8Encoding(false)); return; }
                catch (IOException) { if (i >= 20) throw; Thread.Sleep(50); }
        }

        static int OpenRequest(string[] args, int oi)
        {
            List<string> ids = new List<string>();
            for (int i = oi + 1; i < args.Length && !args[i].StartsWith("--"); i++) ids.Add(args[i]);
            if (ids.Count == 0) return 2;
            try
            {
                using (EventWaitHandle ev = EventWaitHandle.OpenExisting(@"Local\DeskDorm.Open"))
                {
                    AppendReq(string.Join("\n", ids.ToArray()) + "\n");
                    ev.Set();
                    return 0;
                }
            }
            catch { }
            Hub h = new Hub(new string[0], true);
            h.ApplyScan(h.ScanCore());
            if (!File.Exists(h.Godot)) return 1;
            string pf = Hub.ReadPerfFile();
            int gap = pf == "quality" ? 300 : pf == "low" ? 1200 : 600;
            bool first = true;
            foreach (Pet p in h.Pets)
            {
                if (!ids.Contains(p.Id) || p.Running || !Directory.Exists(p.Dir)) continue;
                if (!first) Thread.Sleep(gap);
                first = false;
                try
                {
                    ProcessStartInfo si = new ProcessStartInfo(h.Godot, "--path \"" + p.Dir + "\"");
                    si.WorkingDirectory = p.Dir;
                    si.UseShellExecute = false;
                    Process.Start(si).Dispose();
                }
                catch { continue; }
                DateTime t0 = DateTime.Now;
                while ((DateTime.Now - t0).TotalSeconds < 15 && !Hub.AskReady(p.Port, p.Id)) Thread.Sleep(400);
            }
            return 0;
        }

        static int Snapshot(string[] args, string outPath)
        {
            Hub hub = new Hub(args, true);
            int fi = Array.IndexOf(args, "--fake");
            if (fi >= 0 && fi + 1 < args.Length)
            {
                string[] st = args[fi + 1].Split(',');
                for (int i = 0; i < hub.Pets.Count && i < st.Length; i++)
                {
                    Pet p = hub.Pets[i];
                    p.Pids = new List<int>();
                    if (st[i] == "on" || st[i] == "stay" || st[i] == "closing") p.Pids.Add(1);
                    p.Stay = st[i] == "stay";
                    if (st[i] == "opening" || st[i] == "closing") p.Busy = st[i];
                    if (st[i] == "fail") p.Note = "没打开，再点一次试试";
                }
            }
            else hub.ApplyScan(hub.ScanCore());
            using (Bitmap bmp = new Bitmap(hub.Form.ClientSize.Width, hub.Form.ClientSize.Height))
            {
                using (Graphics g = Graphics.FromImage(bmp)) hub.Form.Draw(g);
                bmp.Save(outPath, ImageFormat.Png);
            }
            return 0;
        }

        static int SelfTest()
        {
            Hub hub = new Hub(new string[0], true);
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("缩放 " + HubForm.S + "，Godot " + (File.Exists(hub.Godot) ? "在" : "没找到") + "：" + hub.Godot);
            ScanResult r = hub.ScanCore();
            hub.ApplyScan(r);
            foreach (Pet p in hub.Pets)
            {
                sb.AppendLine(string.Format("{0}（{1}） id={2} 端口={3} 目录{4} 头像{5} 数据目录={6}",
                    p.Name, p.Role, p.Id, p.Port, Directory.Exists(p.Dir) ? "在" : "没找到", p.Avatar != null ? "有" : "没有", p.DataDir));
                sb.AppendLine("    进程=" + (p.Pids.Count == 0 ? "没开" : string.Join(",", p.Pids.ConvertAll(delegate(int x) { return x.ToString(); }).ToArray()))
                              + "  待着别动=" + p.Stay + "  上次开着=" + p.WantOn);
            }
            sb.AppendLine("一句话：" + hub.Summary());
            sb.AppendLine("开机自动打开：" + hub.AutoStart);
            sb.AppendLine("性能：" + Hub.PerfLabel(Hub.ReadPerfFile()) + "（" + Hub.ReadPerfFile() + "）");
            sb.AppendLine("动作帧数：" + Hub.ReadFpsFile());
            try { sb.AppendLine("全部藏起来：" + (File.ReadAllText(Path.Combine(Hub.Home, "hub_hide.ini")).Contains("hide=1") ? "开着" : "没开")); } catch { sb.AppendLine("全部藏起来：没开"); }
            File.WriteAllText(Path.Combine(Hub.Home, "hub_selftest.log"), sb.ToString(), new UTF8Encoding(false));
            Console.Write(sb.ToString());
            return 0;
        }
    }
}
