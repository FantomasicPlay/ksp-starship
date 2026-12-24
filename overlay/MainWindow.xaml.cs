using System.IO;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Windows;
using System.Windows.Interop;
using System.Windows.Threading;

namespace KspOverlay;

public partial class MainWindow : Window
{
    private const int GWL_EXSTYLE = -20;
    private const int WS_EX_TRANSPARENT = 0x20;
    private const int WS_EX_LAYERED = 0x80000;
    private const int WS_EX_TOOLWINDOW = 0x80;
    private const int WS_EX_NOACTIVATE = 0x8000000;

    [DllImport("user32.dll", SetLastError = true)]
    private static extern int GetWindowLong(IntPtr hWnd, int nIndex);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool UnregisterHotKey(IntPtr hWnd, int id);

    private const uint MOD_CONTROL = 0x0002;
    private const uint MOD_ALT = 0x0001;
    private const int HOTKEY_TOGGLE = 9001;
    private const int HOTKEY_QUIT = 9002;
    private const int HOTKEY_FOLDER = 9003;
    private const int WM_HOTKEY = 0x0312;

    private readonly DispatcherTimer _timer = new();
    private string _telemetryPath = "";
    private string _shipPath = "";
    private long _lastBoosterTicks = -1;
    private long _lastShipTicks = -1;
    private string _attPath = "";
    private string[] _modelPaths = Array.Empty<string>();
    private long _lastAttTicks = -1;
    private readonly long[] _lastModelTicks = { -1, -1 };
    private bool _ready;
    private bool _asking;

    public MainWindow(string scripts)
    {
        InitializeComponent();

        Left = 0;
        Top = 0;
        Width = SystemParameters.PrimaryScreenWidth;
        Height = SystemParameters.PrimaryScreenHeight;

        SetFolder(scripts);

        Loaded += OnLoaded;
        SourceInitialized += OnSourceInitialized;
        Closed += (_, _) => _timer.Stop();
    }

    private void SetFolder(string scripts)
    {
        _telemetryPath = Path.Combine(scripts, "telemetry.json");
        _shipPath = Path.Combine(scripts, "telemetry_ship.json");
        _attPath = Path.Combine(scripts, "telemetry_att.json");
        _modelPaths = new[] { Path.Combine(scripts, "telemetry_model_booster.json"), Path.Combine(scripts, "telemetry_model_ship.json") };
        _lastBoosterTicks = _lastShipTicks = _lastAttTicks = -1;
        _lastModelTicks[0] = _lastModelTicks[1] = -1;
    }

    private void ChangeFolder()
    {
        if (_asking) return;
        _asking = true;
        var scripts = KspFolder.Ask(_telemetryPath);
        _asking = false;
        if (scripts is null) return;
        SetFolder(scripts);
        if (_ready) PushPath();
    }

    private void OnSourceInitialized(object? sender, EventArgs e)
    {
        var hwnd = new WindowInteropHelper(this).Handle;

        var ex = GetWindowLong(hwnd, GWL_EXSTYLE);
        SetWindowLong(hwnd, GWL_EXSTYLE,
            ex | WS_EX_TRANSPARENT | WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE);

        var src = HwndSource.FromHwnd(hwnd);
        src?.AddHook(WndProc);

        RegisterHotKey(hwnd, HOTKEY_TOGGLE, MOD_CONTROL | MOD_ALT, 0x4F);
        RegisterHotKey(hwnd, HOTKEY_QUIT, MOD_CONTROL | MOD_ALT, 0x51);
        RegisterHotKey(hwnd, HOTKEY_FOLDER, MOD_CONTROL | MOD_ALT, 0x46);
    }

    private IntPtr WndProc(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
    {
        if (msg == WM_HOTKEY)
        {
            var id = wParam.ToInt32();
            if (id == HOTKEY_TOGGLE)
            {
                Visibility = Visibility == Visibility.Visible ? Visibility.Hidden : Visibility.Visible;
                handled = true;
            }
            else if (id == HOTKEY_FOLDER)
            {
                handled = true;
                Dispatcher.BeginInvoke(ChangeFolder);
            }
            else if (id == HOTKEY_QUIT)
            {
                UnregisterHotKey(hwnd, HOTKEY_TOGGLE);
                UnregisterHotKey(hwnd, HOTKEY_QUIT);
                UnregisterHotKey(hwnd, HOTKEY_FOLDER);
                handled = true;
                Close();
            }
        }
        return IntPtr.Zero;
    }

    private async void OnLoaded(object sender, RoutedEventArgs e)
    {
        var userData = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "KspOverlay", "WebView2");
        Directory.CreateDirectory(userData);

        try
        {
            var env = await Microsoft.Web.WebView2.Core.CoreWebView2Environment
                .CreateAsync(null, userData);
            await Web.EnsureCoreWebView2Async(env);
        }
        catch (Exception ex)
        {
            App.Log("WebView2: " + ex);
            MessageBox.Show(
                Lang.WebViewFailed + "\n\n" + ex.Message + "\n\n" + Lang.Details + App.LogPath,
                "KSP Overlay", MessageBoxButton.OK, MessageBoxImage.Error);
            Close();
            return;
        }
        Web.CoreWebView2.Settings.AreDefaultContextMenusEnabled = false;
        Web.CoreWebView2.Settings.AreDevToolsEnabled = true;
        Web.CoreWebView2.Settings.IsZoomControlEnabled = false;
        Web.CoreWebView2.Settings.IsStatusBarEnabled = false;

        var ui = Path.Combine(AppContext.BaseDirectory, "ui");
        Web.CoreWebView2.SetVirtualHostNameToFolderMapping(
            "overlay.local", ui, Microsoft.Web.WebView2.Core.CoreWebView2HostResourceAccessKind.Allow);
        Web.CoreWebView2.Navigate("https://overlay.local/index.html");

        Web.CoreWebView2.NavigationCompleted += (_, _) =>
        {
            _ready = true;
            PushPath();
            Opacity = 1;
            App.Log("page loaded");
        };

        _timer.Interval = TimeSpan.FromMilliseconds(50);
        _timer.Tick += (_, _) => Poll();
        _timer.Start();
    }

    private void PushPath()
    {
        var payload = JsonSerializer.Serialize(new { kind = "path", path = _telemetryPath });
        Web.CoreWebView2.PostWebMessageAsString(payload);
    }

    private void Poll()
    {
        if (!_ready) return;
        PollOne(_telemetryPath, "booster", ref _lastBoosterTicks);
        PollOne(_shipPath, "ship", ref _lastShipTicks);
        PollOne(_modelPaths[0], "booster", ref _lastModelTicks[0], "model");
        PollOne(_modelPaths[1], "ship", ref _lastModelTicks[1], "model");
        PollOne(_attPath, "", ref _lastAttTicks, "att");
    }

    private void PollOne(string path, string who, ref long lastTicks, string kind = "telemetry")
    {
        string json;
        long ticks;
        try
        {
            var fi = new FileInfo(path);
            if (!fi.Exists) return;
            if (fi.LastWriteTimeUtc.Ticks == lastTicks) return;
            if (kind != "model" && DateTime.UtcNow - fi.LastWriteTimeUtc > TimeSpan.FromSeconds(3)) return;
            ticks = fi.LastWriteTimeUtc.Ticks;

            using var fs = new FileStream(path, FileMode.Open, FileAccess.Read,
                                          FileShare.ReadWrite | FileShare.Delete);
            using var sr = new StreamReader(fs);
            json = sr.ReadToEnd();
        }
        catch (IOException) { return; }
        catch (UnauthorizedAccessException) { return; }

        if (string.IsNullOrWhiteSpace(json)) return;
        if (json.TrimStart()[0] != '{') return;

        try { using var _ = JsonDocument.Parse(json); }
        catch (JsonException) { return; }

        lastTicks = ticks;
        Web.CoreWebView2.PostWebMessageAsString(
            "{\"kind\":\"" + kind + "\",\"who\":\"" + who + "\",\"data\":" + json + "}");
    }
}
