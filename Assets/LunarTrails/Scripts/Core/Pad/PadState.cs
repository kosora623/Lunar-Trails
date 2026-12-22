using System;
using System.Collections.Generic;

namespace LunarTrails.Core.Pad
{
    /// <summary>
    /// 届いた操作を、判定に渡せる形（押した時刻の一覧、押しているか、カーソルの位置と速さ）にまとめる。
    /// </summary>
    public sealed class PadState
    {
        /// <summary>レーンのボタンを押した記録</summary>
        public readonly struct Press
        {
            public readonly int Lane;
            public readonly double Time;

            public Press(int lane, double time)
            {
                Lane = lane;
                Time = time;
            }
        }

        // 速さを測る間隔（秒）。短すぎると、時刻の細かい誤差で速く見えてしまう
        private const double SpeedSpan = 0.012;
        // これより古い位置は速さの計算に使わない（秒）
        private const double SampleLife = 0.1;

        private readonly bool[] _keys = new bool[6];
        private readonly bool[] _clickButtons = new bool[3];
        private readonly List<KeyValuePair<double, float>> _samples = new List<KeyValuePair<double, float>>();

        /// <summary>前回の Update で新しく押されたレーン</summary>
        public List<Press> Presses { get; } = new List<Press>();

        /// <summary>前回の Update で新しくクリックされた時刻</summary>
        public List<double> Clicks { get; } = new List<double>();

        /// <summary>カーソルの位置（0 = 左端、1 = 右端）。指を離しても、その場に残る</summary>
        public float CursorX { get; private set; } = 0.5f;

        /// <summary>前回の Update までの間で、いちばん速かった速さ（1 秒にマウスレーン何本分か）</summary>
        public float Speed { get; private set; }

        public bool IsKeyHeld(int lane) => _keys[lane];

        public bool IsClickHeld => _clickButtons[0] || _clickButtons[1] || _clickButtons[2];

        /// <summary>毎フレーム 1 回、そのフレームまでに届いた操作を渡す。</summary>
        public void Update(IReadOnlyList<PadEvent> events)
        {
            Presses.Clear();
            Clicks.Clear();
            Speed = 0f;

            foreach (var e in events)
            {
                switch (e.Kind)
                {
                    case PadEventKind.Key:
                        if (e.Down && !_keys[e.Index]) Presses.Add(new Press(e.Index, e.Time));
                        _keys[e.Index] = e.Down;
                        break;
                    case PadEventKind.Click:
                        if (e.Down && !_clickButtons[e.Index]) Clicks.Add(e.Time);
                        _clickButtons[e.Index] = e.Down;
                        break;
                    case PadEventKind.Slider:
                        MoveSlider(e);
                        break;
                    case PadEventKind.Reset:
                        Array.Clear(_keys, 0, _keys.Length);
                        Array.Clear(_clickButtons, 0, _clickButtons.Length);
                        _samples.Clear();
                        break;
                }
            }
        }

        // 速さは「届いた間隔」ではなく「触れた時刻」の差で測る。Wi-Fi でまとめて届いても、速く動いたことにならない。
        private void MoveSlider(PadEvent e)
        {
            // 離れた場所に指を置き直しただけでフリックにならないよう、置いた瞬間から測り直す
            if (e.Down) _samples.Clear();
            _samples.RemoveAll(s => s.Key < e.Time - SampleLife);

            for (int i = _samples.Count - 1; i >= 0; i--)
            {
                double dt = e.Time - _samples[i].Key;
                if (dt < SpeedSpan) continue;
                Speed = Math.Max(Speed, (float)(Math.Abs(e.X - _samples[i].Value) / dt));
                break;
            }
            _samples.Add(new KeyValuePair<double, float>(e.Time, e.X));
            CursorX = Math.Max(0f, Math.Min(1f, e.X));
        }
    }
}
