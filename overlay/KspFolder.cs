using System.IO;
using System.Text.Json;
using System.Windows;
using Microsoft.Win32;

namespace KspOverlay;

internal static class KspFolder
{
    private static string SettingsPath => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "KspOverlay", "settings.json");

    public static string ScriptsOf(string root) => Path.Combine(root, "Ships", "Script");

    public static string? FindRoot(string? path)
    {
        if (string.IsNullOrWhiteSpace(path)) return null;
        try
        {
            for (var dir = new DirectoryInfo(path.Trim().Trim('"')); dir != null; dir = dir.Parent)
                if (File.Exists(Path.Combine(dir.FullName, "KSP_x64.exe"))) return dir.FullName;
        }
        catch (Exception ex) when (ex is ArgumentException or IOException or NotSupportedException or UnauthorizedAccessException) { }
        return null;
    }

    public static string? FromCommandLine(string[] args)
    {
        if (args.Length == 0) return null;
        var root = FindRoot(args[0]);
        return root is null ? null : ScriptsOf(root);
    }

    public static string? Load()
    {
        try
        {
            if (!File.Exists(SettingsPath)) return null;
            using var doc = JsonDocument.Parse(File.ReadAllText(SettingsPath));
            var root = FindRoot(doc.RootElement.GetProperty("kspFolder").GetString());
            return root is null ? null : ScriptsOf(root);
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException or JsonException or KeyNotFoundException or InvalidOperationException)
        {
            App.Log("settings: " + ex.Message);
            return null;
        }
    }

    public static void Save(string root)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(SettingsPath)!);
        File.WriteAllText(SettingsPath, JsonSerializer.Serialize(new { kspFolder = root }));
    }

    public static string? Ask(string? current)
    {
        var start = FindRoot(current);
        while (true)
        {
            var dialog = new OpenFolderDialog { Title = Lang.PickFolder };
            if (start != null) dialog.InitialDirectory = start;
            if (dialog.ShowDialog() != true) return null;

            var root = FindRoot(dialog.FolderName);
            if (root != null)
            {
                Save(root);
                return ScriptsOf(root);
            }

            MessageBox.Show(Lang.NotKsp, "KSP Overlay", MessageBoxButton.OK, MessageBoxImage.Warning);
            start = dialog.FolderName;
        }
    }
}
