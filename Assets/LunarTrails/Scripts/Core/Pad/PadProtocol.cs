using System;
using System.Globalization;

namespace LunarTrails.Core.Pad
{
    /// <summary>
    /// iPad の画面（Resources/Pad/controller.html）と PC の間でやりとりする文字列の決まり。
    /// </summary>
    /// <remarks>
    /// iPad → PC
    ///   k レーン 1か0 時刻     ボタンを押した・離した
    ///   c 番号 1か0 時刻       クリックを押した・離した
    ///   x 位置 1か0 時刻       スライダー（位置は -1 = 左端、+1 = 右端。1 は指を置いた瞬間）
    ///   p iPadの時刻           時計合わせ
    /// PC → iPad
    ///   p iPadの時刻 PCの時刻  時計合わせの返事
    ///   bye                    別の画面がつながったので切る（つなぎ直さない）
    ///
    /// 操作の時刻は、iPad が時計合わせの結果から PC の時計に直した秒。まだ合わせていなければ -1。
    /// </remarks>
    public static class PadProtocol
    {
        /// <summary>届くまでにこれより長くかかったという時刻は信じない（秒）</summary>
        public const double MaxDelay = 0.25;

        private const int LaneCount = 6;
        private const int ClickCount = 3;

        /// <summary>操作の文字列を読む。形が違えば false。</summary>
        /// <param name="receivedAt">PC に届いた時刻</param>
        public static bool TryParse(string message, double receivedAt, out PadEvent result)
        {
            result = default;
            var parts = message.Split(' ');
            if (parts.Length != 4 || !TryNumber(parts[3], out double time)) return false;
            if (parts[2] != "0" && parts[2] != "1") return false;
            bool down = parts[2] == "1";
            time = TouchTime(time, receivedAt);

            switch (parts[0])
            {
                case "k":
                case "c":
                    bool isKey = parts[0] == "k";
                    if (!int.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out int index)) return false;
                    if (index >= (isKey ? LaneCount : ClickCount)) return false;
                    result = new PadEvent(isKey ? PadEventKind.Key : PadEventKind.Click, index, down, 0f, time);
                    return true;
                case "x":
                    if (!TryNumber(parts[1], out double x)) return false;
                    x = Math.Max(-2.0, Math.Min(2.0, x));
                    result = new PadEvent(PadEventKind.Slider, 0, down, (float)(x * 0.5 + 0.5), time);
                    return true;
                default:
                    return false;
            }
        }

        /// <summary>時計合わせの問い合わせなら、返事の文字列を作る。</summary>
        public static bool TryAnswerPing(string message, double now, out string answer)
        {
            answer = null;
            if (!message.StartsWith("p ", StringComparison.Ordinal)) return false;
            string sent = message.Substring(2);
            if (!TryNumber(sent, out _)) return false;
            answer = "p " + sent + " " + now.ToString("F6", CultureInfo.InvariantCulture);
            return true;
        }

        // 時計がまだ合っていない・ずれたときに、未来や大昔の入力にならないようにする
        private static double TouchTime(double time, double receivedAt)
        {
            if (time < 0) return receivedAt;
            return Math.Max(receivedAt - MaxDelay, Math.Min(receivedAt, time));
        }

        private static bool TryNumber(string text, out double value)
            => double.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out value)
               && !double.IsNaN(value) && !double.IsInfinity(value);
    }
}
