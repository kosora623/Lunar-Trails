using System.Collections.Generic;
using System.Diagnostics;
using LunarTrails.Core.Pad;
using LunarTrails.Runtime.Gameplay;
using LunarTrails.Runtime.View;
using UnityEngine;
using UnityEngine.InputSystem;
using Debug = UnityEngine.Debug;

namespace LunarTrails.Runtime.Input
{
    /// <summary>
    /// iPad の画面に出した原寸のコントローラーで遊べるようにする。PrototypePlayer が自動で付ける。
    /// </summary>
    /// <remarks>
    /// メニューで F9 を押すと待ち受けを始め、画面の下に URL を出す。同じ Wi-Fi の iPad の Safari でそれを開く。
    /// オン・オフは次に起動したときも残る。最初はオフ（知らないうちに待ち受けないように）。
    ///
    /// 時刻の合わせ方：iPad は 0.5 秒ごとにこの PC と時計を合わせ、指が触れた時刻を PC の時計に直して送る。
    /// 判定はその時刻でするので、Wi-Fi で届くのが遅れた分は判定のずれにならない（音と光は届いてから出る）。
    /// ブラウザ版（WebGL）は待ち受けができないので、何もしない。
    /// </remarks>
    public sealed class PadInput : MonoBehaviour
    {
        private const string EnabledPref = "LunarTrails.PadEnabled";
        private const string PageResource = "Pad/controller";

        private static readonly double SecondsPerTick = 1.0 / Stopwatch.Frequency;

        private readonly PadState _state = new PadState();
        private readonly List<PadEvent> _none = new List<PadEvent>();
        private PrototypePlayer _player;
        private PadServer _server;
        private string _url;
        private string _error;
        private GUIStyle _style;

        // 受け取りのスレッドで Unity の Time は使えないので、別の時計で測り、読むときに直す
        private static double Now() => Stopwatch.GetTimestamp() * SecondsPerTick;

        /// <summary>iPad がつながっているか。true の間はマウスの代わりに iPad のスライダーを使う。</summary>
        public bool IsConnected { get; private set; }

        public float CursorX => _state.CursorX;
        public float Speed => _state.Speed;
        public bool IsClickHeld => _state.IsClickHeld;
        public bool IsKeyHeld(int lane) => _state.IsKeyHeld(lane);

        /// <summary>このフレームまでに押されたレーン。時刻は Time.realtimeSinceStartupAsDouble と同じ基準。</summary>
        public List<KeyPress> Presses { get; } = new List<KeyPress>();

        /// <summary>このフレームまでにクリックされた時刻（同じ基準）。</summary>
        public List<double> Clicks { get; } = new List<double>();

        /// <summary>届いた操作を読む。PrototypePlayer が毎フレームの最初に呼ぶ。</summary>
        public void Poll()
        {
            IsConnected = _server != null && _server.IsConnected;
            _state.Update(_server != null ? _server.Drain() : _none);

            double toUnityTime = Time.realtimeSinceStartupAsDouble - Now();
            Presses.Clear();
            Clicks.Clear();
            foreach (var press in _state.Presses) Presses.Add(new KeyPress(press.Lane, press.Time + toUnityTime));
            foreach (var click in _state.Clicks) Clicks.Add(click + toUnityTime);
        }

#if !UNITY_WEBGL || UNITY_EDITOR
        private void Awake() => _player = GetComponent<PrototypePlayer>();

        private void OnEnable()
        {
            if (PlayerPrefs.GetInt(EnabledPref, 0) == 1) StartServer();
        }

        private void OnDisable() => StopServer();

        private void Update()
        {
            var keyboard = Keyboard.current;
            if (keyboard == null || _player.IsPlaying || !keyboard.f9Key.wasPressedThisFrame) return;

            bool turnOn = _server == null;
            if (turnOn) StartServer();
            else StopServer();
            PlayerPrefs.SetInt(EnabledPref, turnOn ? 1 : 0);
            PlayerPrefs.Save();
        }

        private void StartServer()
        {
            _error = null;
            var page = Resources.Load<TextAsset>(PageResource);
            if (page == null)
            {
                _error = $"Resources/{PageResource}.html がありません";
                Debug.LogError(_error);
                return;
            }

            var server = new PadServer(page.text, Now);
            try
            {
                server.Start();
            }
            catch (System.Net.Sockets.SocketException e)
            {
                server.Dispose();
                _error = $"iPad の待ち受けを始められませんでした: {e.Message}";
                Debug.LogError(_error);
                return;
            }
            _server = server;
            _url = $"http://{PadServer.LocalAddress() ?? "この PC の IP アドレス"}:{server.Port}/";
            Debug.Log($"iPad コントローラー: {_url}");
        }

        private void StopServer()
        {
            _server?.Dispose();
            _server = null;
            _error = null;
            _state.Update(new[] { new PadEvent(PadEventKind.Reset, 0, false, 0f, 0) });
        }

        private void OnGUI()
        {
            if (_player.IsPlaying || (_server == null && _error == null)) return;
            GuiFont.Apply();
            if (_style == null) _style = new GUIStyle(GUI.skin.label) { fontSize = 20 };

            string text = _error
                ?? (IsConnected ? "iPad: つながっています（F9: オフ）" : $"iPad の Safari で {_url} を開く（F9: オフ）");
            GUI.Label(new Rect(40, Screen.height - 50, Screen.width - 80, 40), text, _style);
        }
#endif
    }
}
