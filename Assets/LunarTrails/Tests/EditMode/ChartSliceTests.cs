using LunarTrails.Core.Charts;
using NUnit.Framework;

namespace LunarTrails.Core.Tests
{
    public class ChartSliceTests
    {
        private static Chart Build(params NoteData[] notes) => ChartBuilder.Build(new ChartData
        {
            version = 1,
            song = "test",
            difficulty = "lnr",
            offsetMs = 500,
            bpm = new[] { new BpmChangeData { beat = 0, value = 120 } },
            notes = notes,
        });

        [Test]
        public void 指定した拍より前のノーツは外れる()
        {
            var chart = Build(
                new NoteData { type = "tap", beat = 2, lane = 0 },
                new NoteData { type = "tap", beat = 4, lane = 1 },
                new NoteData { type = "click", beat = 6 });

            var sliced = ChartSlice.FromBeat(chart, 4);

            Assert.AreEqual(2, sliced.Notes.Count);
            Assert.AreEqual(1, sliced.Notes[0].Index); // Index は元のまま
            Assert.AreEqual(2, sliced.Notes[1].Index);
        }

        [Test]
        public void 途中にかかっているロングも外れる()
        {
            var chart = Build(new NoteData { type = "long", beat = 2, lane = 0, length = 4 });

            Assert.AreEqual(0, ChartSlice.FromBeat(chart, 4).Notes.Count);
        }

        [Test]
        public void 拍0からなら元の譜面のまま()
        {
            var chart = Build(new NoteData { type = "tap", beat = 2, lane = 0 });

            Assert.AreSame(chart, ChartSlice.FromBeat(chart, 0));
        }

        [Test]
        public void 拍の位置をoffset込みの秒に直す()
        {
            var chart = Build();

            // 120BPM で 4 拍 = 2 秒、offset 0.5 秒
            Assert.AreEqual(2.5, ChartSlice.SongTimeAtBeat(chart, 4), 1e-9);
        }
    }
}
