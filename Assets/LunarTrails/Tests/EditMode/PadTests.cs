using System.Collections.Generic;
using System.IO;
using System.Net.Sockets;
using System.Text;
using System.Threading;
using LunarTrails.Core.Pad;
using NUnit.Framework;

namespace LunarTrails.Core.Tests
{
    public class PadTests
    {
        private static PadEvent Parse(string message, double receivedAt = 10)
        {
            Assert.IsTrue(PadProtocol.TryParse(message, receivedAt, out var e), message);
            return e;
        }

        private static PadEvent Slider(float x, double time, bool start = false)
            => new PadEvent(PadEventKind.Slider, 0, start, x, time);

        // ---- 文字列の読み取り ----

        [Test]
        public void ボタンは触れた時刻つきで読む()
        {
            var e = Parse("k 3 1 9.98");
            Assert.AreEqual(PadEventKind.Key, e.Kind);
            Assert.AreEqual(3, e.Index);
            Assert.IsTrue(e.Down);
            Assert.AreEqual(9.98, e.Time, 1e-9);
        }

        [TestCase("-1", 10.0)]    // 時計をまだ合わせていない
        [TestCase("10.5", 10.0)]  // 未来
        [TestCase("3", 9.75)]     // 古すぎる
        public void おかしな時刻は届いた時刻の近くに直す(string time, double expected)
        {
            Assert.AreEqual(expected, Parse("k 0 1 " + time).Time, 1e-9);
        }

        [TestCase("-1", 0f)]
        [TestCase("0", 0.5f)]
        [TestCase("1", 1f)]
        public void スライダーの位置は0から1になる(string x, float expected)
        {
            Assert.AreEqual(expected, Parse($"x {x} 0 10").X, 1e-6f);
        }

        [TestCase("")]
        [TestCase("k 6 1 10")]
        [TestCase("k -1 1 10")]
        [TestCase("c 3 1 10")]
        [TestCase("k 0 2 10")]
        [TestCase("x NaN 0 10")]
        [TestCase("k 0 1 Infinity")]
        [TestCase("z 0 1 10")]
        public void 形の違うものは読まない(string message)
        {
            Assert.IsFalse(PadProtocol.TryParse(message, 10, out _));
        }

        // ---- 状態 ----

        [Test]
        public void 押している間は新しい入力にならない()
        {
            var state = new PadState();
            state.Update(new[] { Parse("k 0 1 9.9"), Parse("k 0 1 9.95") });
            Assert.AreEqual(1, state.Presses.Count);
            Assert.IsTrue(state.IsKeyHeld(0));

            state.Update(new[] { Parse("k 0 0 10"), Parse("k 0 1 10") });
            Assert.AreEqual(1, state.Presses.Count);
        }

        [Test]
        public void 左右のバーは別々のクリックになる()
        {
            var state = new PadState();
            state.Update(new[] { Parse("c 0 1 9.8"), Parse("c 1 1 9.9"), Parse("c 0 0 10") });
            Assert.AreEqual(2, state.Clicks.Count);
            Assert.IsTrue(state.IsClickHeld); // 右のバーはまだ押している
        }

        [Test]
        public void 切れたら全部離す()
        {
            var state = new PadState();
            state.Update(new[] { Parse("k 2 1 10"), Parse("c 0 1 10") });
            state.Update(new[] { new PadEvent(PadEventKind.Reset, 0, false, 0, 10) });
            Assert.IsFalse(state.IsKeyHeld(2));
            Assert.IsFalse(state.IsClickHeld);
        }

        [Test]
        public void 離れた場所に指を置いてもフリックにならない()
        {
            var state = new PadState();
            state.Update(new[] { Slider(0.1f, 1.00, true), Slider(0.1f, 1.02) });
            state.Update(new[] { Slider(0.9f, 1.04, true), Slider(0.9f, 1.06) });
            Assert.AreEqual(0.9f, state.CursorX, 1e-6f);
            Assert.AreEqual(0f, state.Speed, 1e-6f);
        }

        [Test]
        public void まとめて届いても触れた時刻で速さを測る()
        {
            // 1 秒に 1 レーン分の動きが、1 フレームにまとめて届いた
            var events = new List<PadEvent> { Slider(0f, 1.0, true) };
            for (int i = 1; i <= 10; i++) events.Add(Slider(i * 0.008f, 1.0 + i * 0.008));
            var state = new PadState();
            state.Update(events);
            Assert.AreEqual(1f, state.Speed, 0.01f);

            state.Update(new PadEvent[0]);
            Assert.AreEqual(0f, state.Speed); // 動いていないフレーム
        }

        [Test]
        public void 端より外へ払っても速さが出てカーソルは端で止まる()
        {
            var state = new PadState();
            state.Update(new[] { Slider(1f, 1.0, true), Slider(1.1f, 1.02) });
            Assert.AreEqual(1f, state.CursorX);
            Assert.AreEqual(5f, state.Speed, 0.01f);
        }

        // ---- 通信 ----

        [Test]
        public void 画面を配りほかのサイトからの接続は断る()
        {
            using (var server = new PadServer("<p>pad</p>", () => 0))
            {
                server.Start(0);
                StringAssert.EndsWith("<p>pad</p>", Request(server.Port, "GET / HTTP/1.1\r\nHost: a\r\n\r\n"));
                StringAssert.StartsWith("HTTP/1.1 403", Request(server.Port,
                    "GET /ws HTTP/1.1\r\nHost: a\r\nOrigin: http://b\r\nSec-WebSocket-Key: x\r\n\r\n"));
                Assert.IsFalse(server.IsConnected);
            }
        }

        [Test]
        public void つないで送った操作を受け取り切れたら離す()
        {
            using (var server = new PadServer("", () => 5))
            {
                server.Start(0);
                using (var client = new TcpClient("127.0.0.1", server.Port))
                {
                    var stream = client.GetStream();
                    // RFC 6455 の例のキー
                    Write(stream, "GET /ws HTTP/1.1\r\nHost: a\r\nOrigin: http://a\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n\r\n");
                    StringAssert.Contains("s3pPLMBiTxaQ9kYGzzhZRbK+xOo=", ReadHead(stream));
                    SendFrame(stream, "k 4 1 4.99");
                    var events = WaitEvents(server, 2);
                    Assert.AreEqual(PadEventKind.Reset, events[0].Kind);
                    Assert.AreEqual(4, events[1].Index);
                    Assert.AreEqual(4.99, events[1].Time, 1e-9);
                    Assert.IsTrue(server.IsConnected);
                }
                Assert.AreEqual(PadEventKind.Reset, WaitEvents(server, 1)[0].Kind);
                Assert.IsFalse(server.IsConnected);
            }
        }

        private static List<PadEvent> WaitEvents(PadServer server, int count)
        {
            var all = new List<PadEvent>();
            for (int i = 0; i < 200 && all.Count < count; i++)
            {
                all.AddRange(server.Drain());
                Thread.Sleep(10);
            }
            Assert.AreEqual(count, all.Count);
            return all;
        }

        private static void Write(Stream stream, string text)
        {
            var bytes = Encoding.ASCII.GetBytes(text);
            stream.Write(bytes, 0, bytes.Length);
        }

        private static void SendFrame(Stream stream, string text)
        {
            var payload = Encoding.ASCII.GetBytes(text);
            var mask = new byte[] { 1, 2, 3, 4 };
            var frame = new List<byte> { 0x81, (byte)(0x80 | payload.Length) };
            frame.AddRange(mask);
            for (int i = 0; i < payload.Length; i++) frame.Add((byte)(payload[i] ^ mask[i % 4]));
            stream.Write(frame.ToArray(), 0, frame.Count);
        }

        private static string ReadHead(Stream stream)
        {
            var text = new StringBuilder();
            while (!text.ToString().EndsWith("\r\n\r\n")) text.Append((char)stream.ReadByte());
            return text.ToString();
        }

        private static string Request(int port, string request)
        {
            using (var client = new TcpClient("127.0.0.1", port))
            {
                var stream = client.GetStream();
                Write(stream, request);
                return new StreamReader(stream).ReadToEnd();
            }
        }
    }
}
