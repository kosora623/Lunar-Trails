using System.Linq;

namespace LunarTrails.Core.Charts
{
    /// <summary>
    /// 譜面の途中から試しプレイするための切り出し。
    /// </summary>
    public static class ChartSlice
    {
        // 拍の比較の誤差の許容
        private const double Epsilon = 1e-6;

        /// <summary>
        /// 指定した拍の位置を、曲の再生位置（秒）に直す。
        /// </summary>
        public static double SongTimeAtBeat(Chart chart, double beat) => chart.OffsetSeconds + chart.Tempo.BeatToSeconds(beat);

        /// <summary>
        /// 指定した拍の位置から始まるノーツだけを残した譜面を返す。
        /// それより前に始まったノーツ（途中にかかっているロングやトレイルも）は外す。
        /// ノーツの Index はそのまま（元の譜面と照合できるように）。
        /// </summary>
        public static Chart FromBeat(Chart chart, double startBeat)
        {
            if (startBeat <= 0) return chart;
            var notes = chart.Notes.Where(n => n.Beat >= startBeat - Epsilon).ToList();
            return new Chart(chart.Song, chart.Difficulty, chart.Level, chart.Tempo, chart.OffsetSeconds, notes);
        }
    }
}
