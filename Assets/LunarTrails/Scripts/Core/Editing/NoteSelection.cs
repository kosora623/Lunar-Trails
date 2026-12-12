using System;
using System.Collections.Generic;
using System.Linq;
using LunarTrails.Core.Charts;

namespace LunarTrails.Core.Editing
{
    /// <summary>
    /// 譜面エディタの範囲選択：拍の範囲にあるノーツをまとめてコピー・貼り付け・左右反転・削除する。
    /// </summary>
    /// <remarks>
    /// 選択は「拍の範囲」で持つ（ノーツの番号は編集のたびに並び替わるため）。
    /// 範囲に入るかどうかは、ノーツの頭の拍で決める。
    /// </remarks>
    public static class NoteSelection
    {
        private const double Epsilon = 1e-6;

        /// <summary>頭が from〜to（両端を含む）にあるノーツか</summary>
        public static bool InRange(NoteData n, double from, double to) => n.beat >= from - Epsilon && n.beat <= to + Epsilon;

        /// <summary>範囲にあるノーツの数</summary>
        public static int Count(ChartDocument doc, double from, double to) => doc.Notes.Count(n => InRange(n, from, to));

        /// <summary>範囲のノーツを写し取る。拍は from からの相対にする（貼り付け用）。</summary>
        public static List<NoteData> Copy(ChartDocument doc, double from, double to)
        {
            var list = new List<NoteData>();
            foreach (var n in doc.Notes.Where(n => InRange(n, from, to)))
            {
                var c = ChartDataCopy.Clone(n);
                c.beat -= from;
                list.Add(c);
            }
            return list;
        }

        /// <summary>写し取ったノーツを、拍 at から貼り付ける（1 回の編集として元に戻せる）。</summary>
        public static void Paste(ChartDocument doc, IReadOnlyList<NoteData> clipboard, double at)
        {
            if (clipboard == null || clipboard.Count == 0) return;
            doc.Edit(d =>
            {
                var added = clipboard.Select(n =>
                {
                    var c = ChartDataCopy.Clone(n);
                    c.beat = Math.Max(0, c.beat + at);
                    return c;
                });
                d.notes = d.notes.Concat(added).ToArray();
            });
        }

        /// <summary>範囲のノーツを消す</summary>
        public static void Delete(ChartDocument doc, double from, double to)
        {
            if (Count(doc, from, to) == 0) return;
            doc.Edit(d => d.notes = d.notes.Where(n => !InRange(n, from, to)).ToArray());
        }

        /// <summary>範囲のノーツを左右反転する（キーは左右のレーンを入れ替え、マウスは横位置を反転）</summary>
        public static void Mirror(ChartDocument doc, double from, double to)
        {
            if (Count(doc, from, to) == 0) return;
            doc.Edit(d =>
            {
                foreach (var n in d.notes.Where(n => InRange(n, from, to))) MirrorNote(n);
            });
        }

        /// <summary>ノーツ 1 つを左右反転する</summary>
        public static void MirrorNote(NoteData n)
        {
            switch (n.type)
            {
                case "tap":
                case "long":
                case "guide":
                {
                    int width = n.width <= 0 ? 1 : n.width;
                    n.lane = Chart.KeyLaneCount - n.lane - width;
                    break;
                }
                case "track":
                case "flick":
                    n.x = 1f - n.x;
                    break;
                case "trail":
                    if (n.points != null)
                        foreach (var p in n.points) p.x = 1f - p.x;
                    break;
            }
        }
    }
}
