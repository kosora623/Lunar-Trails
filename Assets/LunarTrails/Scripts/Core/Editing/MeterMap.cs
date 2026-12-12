using System;
using System.Collections.Generic;
using System.Linq;
using LunarTrails.Core.Charts;

namespace LunarTrails.Core.Editing
{
    /// <summary>
    /// 拍子（4/4、3/4、7/8 など）から、小節の区切りと小節番号を求める。譜面エディタの小節線に使う。
    /// </summary>
    /// <remarks>
    /// 拍は 4 分音符 1 つ分。7/8 なら 1 小節は 3.5 拍。
    /// 拍子の変化点が小節の途中にあるときは、その位置から新しい小節を始める。
    /// </remarks>
    public sealed class MeterMap
    {
        private readonly struct Segment
        {
            public readonly double StartBeat;
            public readonly int StartMeasure;   // この区間の最初の小節の番号（0 から）
            public readonly double BeatsPerMeasure;

            public Segment(double startBeat, int startMeasure, double beatsPerMeasure)
            {
                StartBeat = startBeat;
                StartMeasure = startMeasure;
                BeatsPerMeasure = beatsPerMeasure;
            }
        }

        private readonly List<Segment> _segments = new List<Segment>();

        public MeterMap(IEnumerable<MeterChangeData> changes)
        {
            var list = (changes ?? Enumerable.Empty<MeterChangeData>())
                .Where(m => m != null && m.numerator > 0 && m.denominator > 0 && m.beat >= 0)
                .OrderBy(m => m.beat).ToList();
            if (list.Count == 0 || list[0].beat > 1e-9) list.Insert(0, new MeterChangeData { beat = 0, numerator = 4, denominator = 4 });

            int measure = 0;
            for (int i = 0; i < list.Count; i++)
            {
                double bpm = BeatsPerMeasure(list[i]);
                if (i > 0)
                {
                    var prev = _segments[_segments.Count - 1];
                    double span = list[i].beat - prev.StartBeat;
                    if (span < 1e-9) _segments.RemoveAt(_segments.Count - 1); // 同じ位置の指定は後のものを使う
                    else measure = prev.StartMeasure + (int)Math.Ceiling(span / prev.BeatsPerMeasure - 1e-9);
                }
                _segments.Add(new Segment(list[i].beat, measure, bpm));
            }
        }

        /// <summary>1 小節が何拍か（4 分音符を 1 拍として）</summary>
        public static double BeatsPerMeasure(MeterChangeData m) => m.numerator * 4.0 / m.denominator;

        private Segment SegmentAt(double beat)
        {
            var s = _segments[0];
            foreach (var seg in _segments)
            {
                if (seg.StartBeat <= beat + 1e-9) s = seg;
                else break;
            }
            return s;
        }

        /// <summary>beat がある小節の番号（0 から）と、その小節の頭からの拍</summary>
        public (int measure, double beatInMeasure) Locate(double beat)
        {
            var s = SegmentAt(beat);
            double rel = beat - s.StartBeat;
            int n = (int)Math.Floor(rel / s.BeatsPerMeasure + 1e-9);
            return (s.StartMeasure + n, rel - n * s.BeatsPerMeasure);
        }

        /// <summary>beat が小節の頭か</summary>
        public bool IsMeasureStart(double beat) => Math.Abs(Locate(beat).beatInMeasure) < 1e-6;

        /// <summary>小節番号（0 から）の頭の拍</summary>
        public double MeasureStartBeat(int measure)
        {
            var s = _segments[0];
            foreach (var seg in _segments)
            {
                if (seg.StartMeasure <= measure) s = seg;
                else break;
            }
            return s.StartBeat + (measure - s.StartMeasure) * s.BeatsPerMeasure;
        }

        /// <summary>beat がある小節の拍子での、1 小節の拍数</summary>
        public double BeatsPerMeasureAt(double beat) => SegmentAt(beat).BeatsPerMeasure;
    }
}
