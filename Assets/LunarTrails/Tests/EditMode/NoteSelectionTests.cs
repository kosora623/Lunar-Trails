using System.Linq;
using LunarTrails.Core.Charts;
using LunarTrails.Core.Editing;
using LunarTrails.Core.Timing;
using NUnit.Framework;

namespace LunarTrails.Core.Tests
{
    public class NoteSelectionTests
    {
        private static ChartDocument Doc(params NoteData[] notes)
        {
            var data = ChartDocument.NewChart();
            data.notes = notes;
            return new ChartDocument(data);
        }

        [Test]
        public void 範囲のノーツをコピーして別の位置に貼り付ける()
        {
            var doc = Doc(
                new NoteData { type = "tap", beat = 4, lane = 0, width = 1 },
                new NoteData { type = "tap", beat = 5, lane = 1, width = 1 },
                new NoteData { type = "tap", beat = 9, lane = 2, width = 1 });

            var clip = NoteSelection.Copy(doc, 4, 5);
            Assert.AreEqual(2, clip.Count);
            Assert.AreEqual(0, clip[0].beat, 1e-9); // 範囲の頭からの拍になる

            NoteSelection.Paste(doc, clip, 16);
            Assert.AreEqual(5, doc.Notes.Count);
            Assert.AreEqual(new[] { 4.0, 5, 9, 16, 17 }, doc.Notes.Select(n => n.beat).ToArray());

            doc.Undo(); // 貼り付けは 1 回で元に戻る
            Assert.AreEqual(3, doc.Notes.Count);
        }

        [Test]
        public void 左右反転でキーとマウスの位置が入れ替わる()
        {
            var doc = Doc(
                new NoteData { type = "tap", beat = 0, lane = 0, width = 2 },
                new NoteData { type = "flick", beat = 1, x = 0.25f, size = 0.25f },
                new NoteData
                {
                    type = "trail", beat = 2, size = 0.2f,
                    points = new[] { new TrailPointData { beat = 0, x = 0.1f }, new TrailPointData { beat = 1, x = 0.7f } },
                });

            NoteSelection.Mirror(doc, 0, 2);

            Assert.AreEqual(4, doc.Notes[0].lane); // レーン 0〜1 → 4〜5
            Assert.AreEqual(0.75f, doc.Notes[1].x, 1e-6);
            Assert.AreEqual(0.9f, doc.Notes[2].points[0].x, 1e-6);
            Assert.AreEqual(0.3f, doc.Notes[2].points[1].x, 1e-6);
        }

        [Test]
        public void 範囲のノーツだけ消す()
        {
            var doc = Doc(
                new NoteData { type = "click", beat = 1 },
                new NoteData { type = "click", beat = 2 },
                new NoteData { type = "click", beat = 3 });

            NoteSelection.Delete(doc, 1.5, 3);

            Assert.AreEqual(1, doc.Notes.Count);
            Assert.AreEqual(1, doc.Notes[0].beat, 1e-9);
        }

        [Test]
        public void 拍子が変わると小節の区切りも変わる()
        {
            // 最初の 2 小節は 4/4（8 拍）、そこから 7/8（1 小節 3.5 拍）
            var map = new MeterMap(new[]
            {
                new MeterChangeData { beat = 0, numerator = 4, denominator = 4 },
                new MeterChangeData { beat = 8, numerator = 7, denominator = 8 },
            });

            Assert.IsTrue(map.IsMeasureStart(4));
            Assert.IsTrue(map.IsMeasureStart(8));
            Assert.IsTrue(map.IsMeasureStart(11.5));
            Assert.IsFalse(map.IsMeasureStart(12));
            Assert.AreEqual(3, map.Locate(11.5).measure); // 0 から数えて 4 小節目
            Assert.AreEqual(11.5, map.MeasureStartBeat(3), 1e-9);
        }

        [Test]
        public void 拍子の指定がなければ4分の4()
        {
            var map = new MeterMap(null);
            Assert.AreEqual(2, map.Locate(9).measure);
            Assert.AreEqual(1, map.Locate(9).beatInMeasure, 1e-9);
        }

        [Test]
        public void いちばん混んでいる1秒のノーツ数を数える()
        {
            var tempo = new TempoMap(new[] { (0.0, 120.0) }); // 1 拍 0.5 秒
            var notes = new[]
            {
                new NoteData { type = "tap", beat = 0 },
                new NoteData { type = "tap", beat = 4 },
                new NoteData { type = "tap", beat = 4.5 },
                new NoteData { type = "tap", beat = 5 },
                new NoteData { type = "tap", beat = 5.5 },   // 4〜5.5 拍 = 0.75 秒の間に 4 個
                new NoteData { type = "guide", beat = 5.25 }, // ガイドは数えない
            };

            var stats = ChartStats.Compute(notes, tempo);

            Assert.AreEqual(5, stats.Total);
            Assert.AreEqual(4, stats.PeakPerSecond);
            Assert.AreEqual(4, stats.PeakBeat, 1e-9);
        }
    }
}
