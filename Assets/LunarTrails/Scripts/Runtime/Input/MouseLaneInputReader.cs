using System.Collections.Generic;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.Controls;
using UnityEngine.InputSystem.LowLevel;

namespace LunarTrails.Runtime.Input
{
    /// <summary>
    /// マウス（トラックパッドを含む）の入力を、マウスレーン内のカーソル位置・速さと、クリックの時刻にする。
    /// </summary>
    /// <remarks>
    /// 画面上のカーソル位置をそのまま使うと、レーンの外に出たり、人によって感度が違ったりする。
    /// そのため OS のカーソルは画面中央に固定して隠し、移動量だけを読んでレーン内の位置を自分で計算する。
    /// Esc キーで固定を外し、ゲーム画面をクリックするとまた固定する。
    ///
    /// クリックの時刻は、キー入力と同じく Input System のイベントの時刻を使う（左右のボタンは区別しない）。
    /// 設定で「クリックの代わりのキー」（2 つまで）を決めていれば、そのキーもクリック（押し続けるとボタンを押したまま）として扱う。
    /// キーはどのキーボードから来てもよい（専用コントローラーは OS によって別のキーボードとして見えることがある）。
    /// 位置と速さは毎フレームの移動量から計算する。
    ///
    /// レバーを使う設定のときは、ゲームパッド・ジョイスティックの横軸（-1〜+1）をそのままカーソル位置（0〜1）にする。
    /// マウスと違って「どこにあるか」を直接読むので、レバーの真ん中がレーンの真ん中になる。
    /// レバーがつながっていなければマウスで動かす。
    /// </remarks>
    [DefaultExecutionOrder(-100)] // ゲーム進行より先に、このフレームのカーソル位置を計算しておく
    public sealed class MouseLaneInputReader : MonoBehaviour
    {
        [Tooltip("カーソルがマウスレーンの端から端まで動くのに必要なマウスの移動量（ピクセル）。小さいほど感度が高い")]
        [SerializeField] private float _pixelsPerLane = 500f;

        private readonly List<double> _clicks = new List<double>();
        private readonly Key[] _clickKeys = { Key.None, Key.None }; // クリックの代わりのキー（None ならなし）

        // レバーの読み取りの揺れ（つまみの抵抗のノイズ）でカーソルが震えないよう、これより小さな動きは無視する（レーン幅に対する割合）
        private const float LeverDeadBand = 0.006f;

        /// <summary>カーソルのマウスレーン内の位置（0 = 左端、1 = 右端）</summary>
        public float CursorX { get; private set; } = 0.5f;

        /// <summary>カーソルの速さ（1 秒にマウスレーン何本分か）。端で止まっていても、マウスを動かした分で計算する。</summary>
        public float Speed { get; private set; }

        public float PixelsPerLane
        {
            get => _pixelsPerLane;
            set => _pixelsPerLane = Mathf.Max(1f, value);
        }

        /// <summary>カーソルを固定するか。メニューでは外し、プレイ中だけ固定する。</summary>
        public bool CaptureCursor
        {
            get => _captureCursor;
            set
            {
                _captureCursor = value;
                LockCursor(value);
            }
        }

        private bool _captureCursor = true;

        /// <summary>レバーでカーソルを動かすか。</summary>
        public bool LeverEnabled { get; set; }

        /// <summary>レバーの向きを逆にするか。</summary>
        public bool LeverInvert { get; set; }

        /// <summary>レバーがつながっていて、今それでカーソルを動かしているか（表示用）。</summary>
        public bool IsUsingLever { get; private set; }

        /// <summary>マウスのボタン（左右どちらか）を押しているか。トレイルの判定に使う。</summary>
        public bool IsButtonHeld
        {
            get
            {
                var mouse = Mouse.current;
                if (mouse != null && (mouse.leftButton.isPressed || mouse.rightButton.isPressed)) return true;
                foreach (var key in _clickKeys)
                {
                    if (key != Key.None && AnyKeyboardHolds(key)) return true;
                }
                return false;
            }
        }

        /// <summary>クリックの代わりのキーを決める。名前は Input System の Key の名前。空や読めない名前ならなし。</summary>
        public void SetClickKey(string keyName) => SetClickKeys(keyName, null);

        /// <summary>クリックの代わりのキーを 2 つまで決める。空や読めない名前ならなし。</summary>
        public void SetClickKeys(string keyName1, string keyName2)
        {
            _clickKeys[0] = ParseKey(keyName1);
            _clickKeys[1] = ParseKey(keyName2);
        }

        private static Key ParseKey(string keyName)
            => !string.IsNullOrEmpty(keyName) && System.Enum.TryParse(keyName, out Key key) ? key : Key.None;

        /// <summary>つながっているキーボードのどれかで key が押されているか。</summary>
        internal static bool AnyKeyboardHolds(Key key)
        {
            foreach (var device in InputSystem.devices)
            {
                if (device is Keyboard keyboard && keyboard[key].isPressed) return true;
            }
            return false;
        }

        private void OnEnable()
        {
            InputSystem.onEvent += OnInputEvent;
            LockCursor(_captureCursor);
        }

        private void OnDisable()
        {
            InputSystem.onEvent -= OnInputEvent;
            LockCursor(false);
        }

        private void Update()
        {
            var mouse = Mouse.current;
            if (mouse == null) return;

            if (Keyboard.current != null && Keyboard.current.escapeKey.wasPressedThisFrame) LockCursor(false);
            if (_captureCursor && mouse.leftButton.wasPressedThisFrame && Cursor.lockState != CursorLockMode.Locked) LockCursor(true);

            float dt = Time.unscaledDeltaTime;

            float leverX = 0f;
            IsUsingLever = LeverEnabled && TryReadLever(out leverX);
            if (IsUsingLever)
            {
                float target = Mathf.Clamp01((LeverInvert ? -leverX : leverX) * 0.5f + 0.5f);
                float leverMoved = target - CursorX;
                if (Mathf.Abs(leverMoved) < LeverDeadBand && target > 0f && target < 1f) leverMoved = 0f; // 端に着いたときは揃える
                CursorX += leverMoved;
                Speed = dt > 0 ? Mathf.Abs(leverMoved) / dt : 0f;
                return;
            }

            // delta は、このフレームの間にマウスが動いた量（ピクセル）
            float moved = mouse.delta.ReadValue().x / _pixelsPerLane;
            CursorX = Mathf.Clamp01(CursorX + moved);
            Speed = dt > 0 ? Mathf.Abs(moved) / dt : 0f;
        }

        /// <summary>前回呼んでからクリックされた時刻（Time.realtimeSinceStartupAsDouble と同じ基準）を返す。</summary>
        public List<double> DrainClicks()
        {
            var result = new List<double>(_clicks);
            _clicks.Clear();
            return result;
        }

        /// <summary>
        /// レバーの横軸（-1 = 左、+1 = 右）を読む。ジョイスティック（専用コントローラーはこれ）を先に見て、なければゲームパッドの左スティック。
        /// </summary>
        private static bool TryReadLever(out float x)
        {
            var joystick = Joystick.current;
            if (joystick != null && joystick.stick != null)
            {
                x = joystick.stick.x.ReadValue();
                return true;
            }
            var gamepad = Gamepad.current;
            if (gamepad != null)
            {
                x = gamepad.leftStick.x.ReadValue();
                return true;
            }
            x = 0f;
            return false;
        }

        public void Clear()
        {
            _clicks.Clear();
            CursorX = 0.5f;
            Speed = 0f;
        }

        private static void LockCursor(bool locked)
        {
            Cursor.lockState = locked ? CursorLockMode.Locked : CursorLockMode.None;
            Cursor.visible = !locked;
        }

        private void OnInputEvent(InputEventPtr eventPtr, InputDevice device)
        {
            if (!eventPtr.IsA<StateEvent>() && !eventPtr.IsA<DeltaStateEvent>()) return;

            if (device is Mouse mouse)
            {
                if (WasPressedInEvent(mouse.leftButton, eventPtr) || WasPressedInEvent(mouse.rightButton, eventPtr))
                    _clicks.Add(eventPtr.time);
            }
            else if (device is Keyboard keyboard)
            {
                foreach (var key in _clickKeys)
                {
                    if (key != Key.None && WasPressedInEvent(keyboard[key], eventPtr))
                    {
                        _clicks.Add(eventPtr.time);
                        break; // 2 つのキーを同時に押しても 1 回のクリック
                    }
                }
            }
        }

        // onEvent はイベントが反映される前に呼ばれるので、ReadValue() が直前の状態になる
        private static bool WasPressedInEvent(ButtonControl button, InputEventPtr eventPtr)
        {
            if (!button.ReadValueFromEvent(eventPtr, out float next)) return false;
            return !button.IsValueConsideredPressed(button.ReadValue()) && button.IsValueConsideredPressed(next);
        }
    }
}
