using System.IO;
using System.Threading;
using System.Windows;

namespace KspOverlay;

public partial class App : Application
{
    private static Mutex? _single;

    public static string LogPath => Path.Combine(Path.GetTempPath(), "KspOverlay.log");

    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);

        _single = new Mutex(true, @"Local\KspOverlaySingleInstance", out var isNew);
        if (!isNew)
        {
            MessageBox.Show(Lang.AlreadyRunning, "KSP Overlay", MessageBoxButton.OK, MessageBoxImage.Information);
            Shutdown();
            return;
        }

        DispatcherUnhandledException += (_, args) =>
        {
            Log("UI: " + args.Exception);
            MessageBox.Show(Lang.Error + args.Exception.Message + "\n\n" + Lang.Details + LogPath,
                            "KSP Overlay", MessageBoxButton.OK, MessageBoxImage.Error);
            args.Handled = true;
            Shutdown();
        };
        AppDomain.CurrentDomain.UnhandledException += (_, args) => Log("domain: " + args.ExceptionObject);

        Log("start");

        var scripts = KspFolder.FromCommandLine(e.Args) ?? KspFolder.Load() ?? KspFolder.Ask(null);
        if (scripts is null)
        {
            Shutdown();
            return;
        }

        var window = new MainWindow(scripts);
        window.Closed += (_, _) => Shutdown();
        MainWindow = window;
        window.Show();
    }

    public static void Log(string msg)
    {
        try { File.AppendAllText(LogPath, $"{DateTime.Now:HH:mm:ss}  {msg}{Environment.NewLine}"); }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
    }
}
