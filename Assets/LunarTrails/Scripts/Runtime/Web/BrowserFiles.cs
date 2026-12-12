using System.Runtime.InteropServices;

namespace LunarTrails.Runtime.Web
{
    /// <summary>
    /// ブラウザ版（WebGL）で PC のファイルを開く・保存するための入り口。
    /// 中身は Assets/LunarTrails/Plugins/WebGL/BrowserFiles.jslib。
    /// </summary>
    /// <remarks>
    /// ブラウザ版ではファイルのパスを直接読み書きできないので、
    /// 開くときはファイル選択の画面（かドロップ）、保存するときはダウンロードにする。
    /// 開いたファイルは、指定した GameObject のメソッドに「ファイル名 + 改行 + 中身」の文字列で届く（SplitPayload で分ける）。
    /// ブラウザ版以外では何もしない（IsAvailable が false）。
    /// </remarks>
    public static class BrowserFiles
    {
#if UNITY_WEBGL && !UNITY_EDITOR
        public static bool IsAvailable => true;

        [DllImport("__Internal")] private static extern void LunarTrails_OpenFile(string gameObject, string method, string accept, int asText);
        [DllImport("__Internal")] private static extern void LunarTrails_EnableDrop(string gameObject, string chartMethod, string audioMethod);
        [DllImport("__Internal")] private static extern void LunarTrails_Download(string fileName, string text);
        [DllImport("__Internal")] private static extern void LunarTrails_SetUnsavedWarning(int on);
        [DllImport("__Internal")] private static extern void LunarTrails_ComputePeaks(string url, string gameObject, string method, int peaksPerSecond);

        /// <summary>ファイルを選ばせて、中身の文字列を渡す（譜面用）。</summary>
        public static void OpenText(string gameObject, string method, string accept) => LunarTrails_OpenFile(gameObject, method, accept, 1);

        /// <summary>ファイルを選ばせて、blob: の URL を渡す（音声用）。</summary>
        public static void OpenUrl(string gameObject, string method, string accept) => LunarTrails_OpenFile(gameObject, method, accept, 0);

        /// <summary>画面へのドロップで開けるようにする。.json / .sus は chartMethod に中身、音声は audioMethod に URL が届く。</summary>
        public static void EnableDrop(string gameObject, string chartMethod, string audioMethod) => LunarTrails_EnableDrop(gameObject, chartMethod, audioMethod);

        public static void Download(string fileName, string text) => LunarTrails_Download(fileName, text);

        public static void SetUnsavedWarning(bool on) => LunarTrails_SetUnsavedWarning(on ? 1 : 0);

        /// <summary>
        /// 音声（blob: の URL）をブラウザで読み、波形（1 秒あたり peaksPerSecond 個の音の大きさ）を作って渡す。
        /// 「1 秒あたりの数 + 改行 + 値をカンマでつないだもの」が届く。
        /// </summary>
        public static void ComputePeaks(string url, string gameObject, string method, int peaksPerSecond) => LunarTrails_ComputePeaks(url, gameObject, method, peaksPerSecond);
#else
        public static bool IsAvailable => false;

        public static void OpenText(string gameObject, string method, string accept) { }
        public static void OpenUrl(string gameObject, string method, string accept) { }
        public static void EnableDrop(string gameObject, string chartMethod, string audioMethod) { }
        public static void Download(string fileName, string text) { }
        public static void SetUnsavedWarning(bool on) { }
        public static void ComputePeaks(string url, string gameObject, string method, int peaksPerSecond) { }
#endif

        /// <summary>「ファイル名 + 改行 + 中身」を分ける。</summary>
        public static (string name, string body) SplitPayload(string payload)
        {
            int newline = payload.IndexOf('\n');
            return newline < 0 ? ("", payload) : (payload.Substring(0, newline), payload.Substring(newline + 1));
        }
    }
}
