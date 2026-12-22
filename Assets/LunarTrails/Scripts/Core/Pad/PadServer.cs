using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.NetworkInformation;
using System.Net.Sockets;
using System.Security.Cryptography;
using System.Text;
using System.Threading;

namespace LunarTrails.Core.Pad
{
    /// <summary>
    /// iPad のブラウザに操作画面を配り、その操作を受け取る小さなサーバー（HTTP と WebSocket）。
    /// </summary>
    /// <remarks>
    /// Unity の HttpListener は WebSocket を受けられないので、必要な分だけをここで処理する。
    /// 受け取りは専用のスレッドで行い、ゲームは毎フレーム Drain() で取り出す。
    /// 操作を受け取る相手は 1 台だけ。新しくつながったら、前の相手には "bye" を送って切る。
    /// </remarks>
    public sealed class PadServer : IDisposable
    {
        public const int DefaultPort = 8765;

        // iPad は 0.5 秒ごとに時計合わせを送ってくる。これだけ何も来なければ切れたとみなす（ミリ秒）
        private const int SilenceTimeout = 4000;
        private const int MaxHeaderBytes = 16 * 1024;
        private const int MaxMessageBytes = 1024;
        private const string WebSocketGuid = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";

        private readonly byte[] _page;
        private readonly Func<double> _now;
        private readonly object _lock = new object();
        private List<PadEvent> _events = new List<PadEvent>();
        private readonly HashSet<TcpClient> _clients = new HashSet<TcpClient>();
        private TcpClient _pad;          // 操作を受け取っている相手
        private TcpListener _listener;
        private volatile bool _stopped;

        /// <param name="pageHtml">配る操作画面</param>
        /// <param name="now">時計（秒）。別のスレッドから呼ばれるので、Unity の Time は使えない</param>
        public PadServer(string pageHtml, Func<double> now)
        {
            _page = Encoding.UTF8.GetBytes(pageHtml);
            _now = now;
        }

        public int Port { get; private set; }

        /// <summary>iPad がつながっているか</summary>
        public bool IsConnected
        {
            get { lock (_lock) return _pad != null; }
        }

        /// <summary>待ち受けを始める。port が使われていたら、続く番号を順に試す。</summary>
        public void Start(int port = DefaultPort, int tries = 5)
        {
            for (int i = 0; ; i++)
            {
                var listener = new TcpListener(IPAddress.Any, port + i);
                try
                {
                    listener.Start();
                    _listener = listener;
                    Port = ((IPEndPoint)listener.LocalEndpoint).Port;
                    break;
                }
                catch (SocketException) when (i + 1 < tries)
                {
                }
            }
            new Thread(AcceptLoop) { IsBackground = true, Name = "PadServer" }.Start();
        }

        /// <summary>前回呼んでから届いた操作を、届いた順に返す。</summary>
        public List<PadEvent> Drain()
        {
            lock (_lock)
            {
                var result = _events;
                _events = new List<PadEvent>();
                return result;
            }
        }

        public void Dispose()
        {
            _stopped = true;
            _listener?.Stop();
            lock (_lock)
            {
                foreach (var client in _clients) client.Close();
            }
        }

        /// <summary>
        /// iPad から見えるかもしれない、この PC の IPv4 アドレス。ふだんの通信に使っているものが先頭。
        /// </summary>
        /// <remarks>PC のモバイルホットスポットに iPad をつなぐと、ふだんの Wi-Fi とは別のアドレスになるので、全部返す。</remarks>
        public static List<string> LocalAddresses()
        {
            var result = new List<string>();
            string main = MainAddress();
            if (main != null) result.Add(main);
            try
            {
                foreach (var network in NetworkInterface.GetAllNetworkInterfaces())
                {
                    if (network.OperationalStatus != OperationalStatus.Up || IsVirtualMachine(network.Description)) continue;
                    foreach (var unicast in network.GetIPProperties().UnicastAddresses)
                    {
                        if (unicast.Address.AddressFamily != AddressFamily.InterNetwork || IPAddress.IsLoopback(unicast.Address)) continue;
                        string address = unicast.Address.ToString();
                        bool isUnassigned = address.StartsWith("169.254.", StringComparison.Ordinal);
                        if (!isUnassigned && !result.Contains(address)) result.Add(address);
                    }
                }
            }
            catch (NetworkInformationException)
            {
                // 一覧を取れない環境では、先頭の 1 つだけを使う
            }
            return result;
        }

        // 仮想マシン用のアダプター。iPad からは見えない
        private static bool IsVirtualMachine(string description)
            => description.Contains("Hyper-V") || description.Contains("VirtualBox") || description.Contains("VMware");

        private static string MainAddress()
        {
            try
            {
                // UDP の Connect は何も送らず、使う経路だけを決める
                using (var socket = new Socket(AddressFamily.InterNetwork, SocketType.Dgram, ProtocolType.Udp))
                {
                    socket.Connect("10.255.255.255", 1);
                    return ((IPEndPoint)socket.LocalEndPoint).Address.ToString();
                }
            }
            catch (SocketException)
            {
                return null;
            }
        }

        private void AcceptLoop()
        {
            while (!_stopped)
            {
                TcpClient client;
                try
                {
                    client = _listener.AcceptTcpClient();
                }
                catch (Exception) when (_stopped)
                {
                    return;
                }
                catch (SocketException)
                {
                    continue;
                }

                lock (_lock)
                {
                    if (_stopped)
                    {
                        client.Close();
                        return;
                    }
                    _clients.Add(client);
                }
                new Thread(() => Serve(client)) { IsBackground = true, Name = "PadClient" }.Start();
            }
        }

        private void Serve(TcpClient client)
        {
            try
            {
                client.NoDelay = true; // 小さなデータをまとめずにすぐ送る
                client.ReceiveTimeout = SilenceTimeout;
                client.SendTimeout = SilenceTimeout;
                var stream = client.GetStream();
                var (path, headers) = ReadRequest(stream);

                if (path == "/ws") ServeWebSocket(client, stream, headers);
                else if (path == "/") Respond(stream, "200 OK", "text/html; charset=utf-8", _page);
                else Respond(stream, "404 Not Found", "text/plain", new byte[0]);
            }
            catch (Exception e) when (e is IOException || e is SocketException || e is ObjectDisposedException || e is InvalidOperationException)
            {
                // 相手が切った・形のおかしい通信。この相手との接続を終えるだけでよい
            }
            finally
            {
                lock (_lock)
                {
                    _clients.Remove(client);
                    if (_pad == client)
                    {
                        _pad = null;
                        _events.Add(new PadEvent(PadEventKind.Reset, 0, false, 0f, _now()));
                    }
                }
                client.Close();
            }
        }

        // ===== HTTP =====

        private static (string path, Dictionary<string, string> headers) ReadRequest(Stream stream)
        {
            var bytes = new List<byte>();
            while (true)
            {
                int b = stream.ReadByte();
                if (b < 0) throw new IOException("途中で切れた");
                bytes.Add((byte)b);
                int n = bytes.Count;
                if (n >= 4 && bytes[n - 4] == '\r' && bytes[n - 3] == '\n' && bytes[n - 2] == '\r' && bytes[n - 1] == '\n') break;
                if (n > MaxHeaderBytes) throw new IOException("ヘッダーが長すぎる");
            }

            var lines = Encoding.ASCII.GetString(bytes.ToArray()).Split(new[] { "\r\n" }, StringSplitOptions.RemoveEmptyEntries);
            var first = lines.Length > 0 ? lines[0].Split(' ') : new string[0];
            if (first.Length < 2 || first[0] != "GET") throw new IOException("GET 以外は受け付けない");

            var headers = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            for (int i = 1; i < lines.Length; i++)
            {
                int colon = lines[i].IndexOf(':');
                if (colon > 0) headers[lines[i].Substring(0, colon)] = lines[i].Substring(colon + 1).Trim();
            }
            return (first[1].Split('?')[0], headers);
        }

        private static void Respond(Stream stream, string status, string contentType, byte[] body)
        {
            var head = Encoding.ASCII.GetBytes(
                $"HTTP/1.1 {status}\r\nContent-Type: {contentType}\r\nContent-Length: {body.Length}\r\n" +
                "Cache-Control: no-store\r\nConnection: close\r\n\r\n");
            stream.Write(head, 0, head.Length);
            stream.Write(body, 0, body.Length);
        }

        // ===== WebSocket =====

        private void ServeWebSocket(TcpClient client, Stream stream, Dictionary<string, string> headers)
        {
            headers.TryGetValue("Host", out string host);
            // ほかのサイトのページから勝手に操作されないよう、このサーバーが配った画面からの接続だけを受ける
            bool sameOrigin = !headers.TryGetValue("Origin", out string origin) || origin == "http://" + host;
            if (!sameOrigin || !headers.TryGetValue("Sec-WebSocket-Key", out string key))
            {
                Respond(stream, "403 Forbidden", "text/plain", new byte[0]);
                return;
            }

            string accept;
            using (var sha1 = SHA1.Create())
                accept = Convert.ToBase64String(sha1.ComputeHash(Encoding.ASCII.GetBytes(key + WebSocketGuid)));
            var head = Encoding.ASCII.GetBytes(
                "HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n" +
                $"Sec-WebSocket-Accept: {accept}\r\n\r\n");
            stream.Write(head, 0, head.Length);

            lock (_lock)
            {
                _pad = client;
                _events.Add(new PadEvent(PadEventKind.Reset, 0, false, 0f, _now()));
            }

            var input = new BufferedStream(stream, 4096);
            while (!_stopped)
            {
                int opcode = ReadFrame(input, out byte[] payload);
                double receivedAt = _now();
                if (opcode == 0x8) return;                                 // 切断
                if (opcode == 0x9) WriteFrame(stream, 0xA, payload);       // ping → pong
                if (opcode != 0x1) continue;
                if (!IsPad(client))
                {
                    // 新しい相手に入れ替わった。つなぎ直しの取り合いにならないよう、つなぎ直さないでと伝える
                    WriteFrame(stream, 0x1, Encoding.ASCII.GetBytes("bye"));
                    return;
                }

                string message = Encoding.UTF8.GetString(payload);
                if (PadProtocol.TryAnswerPing(message, receivedAt, out string answer))
                {
                    WriteFrame(stream, 0x1, Encoding.UTF8.GetBytes(answer));
                }
                else if (PadProtocol.TryParse(message, receivedAt, out var padEvent))
                {
                    lock (_lock)
                    {
                        if (_pad == client) _events.Add(padEvent);
                    }
                }
            }
        }

        private bool IsPad(TcpClient client)
        {
            lock (_lock) return _pad == client;
        }

        private static int ReadFrame(Stream stream, out byte[] payload)
        {
            var head = ReadExactly(stream, 2);
            bool isFinal = (head[0] & 0x80) != 0;
            bool isMasked = (head[1] & 0x80) != 0;
            int length = head[1] & 0x7F;
            if (length == 126)
            {
                var extended = ReadExactly(stream, 2);
                length = (extended[0] << 8) | extended[1];
            }
            // 操作画面が送るのは短い 1 フレームの文字だけ
            if (!isFinal || !isMasked || length > MaxMessageBytes) throw new IOException("扱わない形の通信");

            var mask = ReadExactly(stream, 4);
            payload = ReadExactly(stream, length);
            for (int i = 0; i < length; i++) payload[i] ^= mask[i % 4];
            return head[0] & 0x0F;
        }

        private static byte[] ReadExactly(Stream stream, int count)
        {
            var buffer = new byte[count];
            int read = 0;
            while (read < count)
            {
                int n = stream.Read(buffer, read, count - read);
                if (n <= 0) throw new IOException("途中で切れた");
                read += n;
            }
            return buffer;
        }

        // 送るのは時計合わせの返事だけなので、125 バイトを超えない
        private static void WriteFrame(Stream stream, int opcode, byte[] payload)
        {
            if (payload.Length > 125) throw new IOException("長すぎる");
            var frame = new byte[2 + payload.Length];
            frame[0] = (byte)(0x80 | opcode);
            frame[1] = (byte)payload.Length;
            Array.Copy(payload, 0, frame, 2, payload.Length);
            stream.Write(frame, 0, frame.Length);
        }
    }
}
