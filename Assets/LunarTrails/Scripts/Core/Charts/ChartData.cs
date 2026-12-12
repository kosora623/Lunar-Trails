using System;

namespace LunarTrails.Core.Charts
{
    // 譜面 JSON をそのまま写した「読み込み用の箱」。
    // フィールド名は JSON のキーと一致させること（Unity の JsonUtility がフィールド名で読むため）。
    // ゲーム中はこれを直接使わず、ChartBuilder で Chart（秒に変換済み）にしてから使う。
    //
    // 形式の説明は docs/chart-format.md を参照。

    [Serializable]
    public class ChartData
    {
        public int version;
        public string song;
        public string difficulty;
        public float level;
        public double offsetMs;
        public BpmChangeData[] bpm;
        /// <summary>拍子の変化点（省略可。なければ 4/4）。小節線の表示にだけ使い、判定には関係しない。</summary>
        public MeterChangeData[] meter;
        public NoteData[] notes;
    }

    /// <summary>拍子の変化点。beat はその拍子が始まる位置（小節の頭）。7/8 なら numerator 7、denominator 8。</summary>
    [Serializable]
    public class MeterChangeData
    {
        public double beat;
        public int numerator;
        public int denominator;
    }

    [Serializable]
    public class BpmChangeData
    {
        public double beat;
        public double value;
    }

    /// <summary>
    /// ノーツ1個分。種類によって使う項目が違うので、使わない項目は 0 や空のままになる。
    /// </summary>
    [Serializable]
    public class NoteData
    {
        /// <summary>tap / long / guide / click / track / flick / trail</summary>
        public string type;
        public double beat;

        // キーレーン用（tap, long, guide）
        public int lane;
        public int width;
        public double length;

        // マウスレーン用（track, flick, trail）
        public float x;
        public float size;

        // トレイル用
        public bool endFlick;
        public TrailPointData[] points;
    }

    [Serializable]
    public class TrailPointData
    {
        /// <summary>トレイルの始点からの拍</summary>
        public double beat;
        public float x;
        /// <summary>前の点からのつなぎ方。linear / smooth。省略時は linear。</summary>
        public string curve;
    }
}
