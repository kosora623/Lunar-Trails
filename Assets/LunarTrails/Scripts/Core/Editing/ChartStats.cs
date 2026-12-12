using System;
using System.Collections.Generic;
using System.Linq;
using LunarTrails.Core.Charts;
using LunarTrails.Core.Timing;

namespace LunarTrails.Core.Editing
{
    /// <summary>
    /// 譜面エディタに出す、ノーツの数と密度。難易度の目安にする。
    /// </summary>
    public sealed class ChartStats
    {
        /// <summary>種類ごとの数（tap / long / guide / click / track / flick / trail の順）</summary>
        public IReadOnlyList<(string type, int count)> Counts { get; private set; }

        /// <summary>ガイドを除いた合計（叩く・合わせるノーツの数）</summary>
        public int Total { get; private set; }

        /// <summary>いちばん混んでいる 1 秒間のノーツ数（ガイドを除く）</summary>
        public int PeakPerSecond { get; private set; }

        /// <summary>いちばん混んでいる 1 秒間が始まる拍</summary>
        public double PeakBeat { get; private set; }

        /// <summary>最初のノーツから最後のノーツまでの、平均の 1 秒あたりのノーツ数</summary>
        public double AveragePerSecond { get; private set; }

        public static readonly string[] Types = { "tap", "long", "guide", "click", "track", "flick", "trail" };

        public static ChartStats Compute(IReadOnlyList<NoteData> notes, TempoMap tempo)
        {
            var stats = new ChartStats
            {
                Counts = Types.Select(t => (t, notes.Count(n => n.type == t))).ToList(),
            };
            var counted = notes.Where(n => n.type != "guide").OrderBy(n => n.beat).ToList();
            stats.Total = counted.Count;
            if (counted.Count == 0) return stats;

            var times = counted.Select(n => tempo.BeatToSeconds(n.beat)).ToList();
            // 1 秒の幅を動かしながら、いちばん多く入る所を探す
            int start = 0;
            for (int end = 0; end < times.Count; end++)
            {
                while (times[end] - times[start] >= 1.0) start++;
                int inWindow = end - start + 1;
                if (inWindow > stats.PeakPerSecond)
                {
                    stats.PeakPerSecond = inWindow;
                    stats.PeakBeat = counted[start].beat;
                }
            }
            double span = times[times.Count - 1] - times[0];
            stats.AveragePerSecond = span > 0 ? counted.Count / span : counted.Count;
            return stats;
        }
    }
}
