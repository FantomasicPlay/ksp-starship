using System.Globalization;

namespace KspOverlay;

internal static class Lang
{
    private static readonly bool Ru = CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "ru";

    private static string T(string ru, string en) => Ru ? ru : en;

    public static string AlreadyRunning => T(
        "KSP Overlay уже запущен.\n\nCtrl+Alt+O: показать или спрятать\nCtrl+Alt+F: сменить папку игры\nCtrl+Alt+Q: выход",
        "KSP Overlay is already running.\n\nCtrl+Alt+O: show or hide\nCtrl+Alt+F: change the game folder\nCtrl+Alt+Q: quit");
    public static string Error => T("Ошибка: ", "Error: ");
    public static string Details => T("Подробности: ", "Details: ");
    public static string WebViewFailed => T("Не удалось запустить WebView2.", "Could not start WebView2.");
    public static string PickFolder => T(
        "Выберите папку игры, где лежит KSP_x64.exe",
        "Choose the game folder that contains KSP_x64.exe");
    public static string NotKsp => T(
        "В этой папке нет KSP_x64.exe. Выберите папку, в которую установлена игра.",
        "KSP_x64.exe was not found in this folder. Choose the folder where the game is installed.");
}
