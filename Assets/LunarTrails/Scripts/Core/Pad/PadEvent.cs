namespace LunarTrails.Core.Pad
{
    public enum PadEventKind
    {
        /// <summary>キーレーンのボタン（Index = レーン 0〜5）</summary>
        Key,
        /// <summary>クリックのボタン（Index = 0 左のバー、1 右のバー、2 つまみ）</summary>
        Click,
        /// <summary>スライダーの位置（X）</summary>
        Slider,
        /// <summary>接続が切れた・入れ替わった。押しているものを全部離す</summary>
        Reset,
    }

    /// <summary>iPad の画面コントローラーから届いた操作 1 つ分。</summary>
    public readonly struct PadEvent
    {
        public readonly PadEventKind Kind;
        public readonly int Index;
        /// <summary>押したら true、離したら false。Slider では、指を置いた瞬間なら true</summary>
        public readonly bool Down;
        /// <summary>スライダーの位置（0 = 左端、1 = 右端）。端より外を触っているときは 0〜1 をはみ出す</summary>
        public readonly float X;
        /// <summary>指が触れた時刻（PadServer に渡した時計の秒）。届いた時刻ではない</summary>
        public readonly double Time;

        public PadEvent(PadEventKind kind, int index, bool down, float x, double time)
        {
            Kind = kind;
            Index = index;
            Down = down;
            X = x;
            Time = time;
        }
    }
}
