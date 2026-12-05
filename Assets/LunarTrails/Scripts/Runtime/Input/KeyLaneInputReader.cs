using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.Controls;
using UnityEngine.InputSystem.LowLevel;

namespace LunarTrails.Runtime.Input
{
    /// <summary>キーが押された記録。</summary>
    public readonly struct KeyPress
    {
        public readonly int Lane;
        /// <summary>押された時刻。Time.realtimeSinceStartupAsDouble と同じ基準（秒）。</summary>
        public readonly double RealTime;

        public KeyPress(int lane, double realTime)
        {
            Lane = lane;
            RealTime = realTime;
        }
    }

    /// <summary>
    /// 6K のキー入力を、押された正確な時刻つきで集める。
    /// </summary>
    /// <remarks>
    /// Update で Keyboard.current.xxx.wasPressedThisFrame を見る方法だと、時刻がフレーム単位
    /// （60fps で最大約 17ms の誤差）になってしまう。±40ms の判定には大きいので、
    /// Input System の入力イベントに付いている時刻を使う。
    ///
    /// 使い方：毎フレーム DrainPresses() で溜まった入力を取り出す。
    /// </remarks>
    public sealed class KeyLaneInputReader : MonoBehaviour
    {
        // 企画書の決定事項 5：初期設定は S D F と J K L。設定画面の値は SetLaneKeys で差し替える。
        [SerializeField]
        private Key[] _laneKeys = { Key.S, Key.D, Key.F, Key.J, Key.K, Key.L };

        // 各レーンの 2 つ目のキー（None なら割り当てなし）。1 つのレーンを 2 本の指で交互に叩くためのもの。
        [SerializeField]
        private Key[] _secondKeys = { Key.None, Key.None, Key.None, Key.None, Key.None, Key.None };

        private readonly List<KeyPress> _buffer = new List<KeyPress>();

        public IReadOnlyList<Key> LaneKeys => _laneKeys;

        public IReadOnlyList<Key> SecondKeys => _secondKeys;

        /// <summary>
        /// キー配置を変える。名前は Input System の Key の名前（"S" や "Space" など）。
        /// キー 1 は読めない名前のレーンだと今のキーのまま。キー 2 は空や読めない名前なら割り当てなしになる。
        /// </summary>
        public void SetLaneKeys(IReadOnlyList<string> keyNames, IReadOnlyList<string> secondKeyNames = null)
        {
            for (int lane = 0; lane < _laneKeys.Length && lane < keyNames.Count; lane++)
            {
                if (Enum.TryParse(keyNames[lane], out Key key) && key != Key.None)
                    _laneKeys[lane] = key;
            }
            for (int lane = 0; lane < _secondKeys.Length; lane++)
            {
                string name = secondKeyNames != null && lane < secondKeyNames.Count ? secondKeyNames[lane] : null;
                _secondKeys[lane] = !string.IsNullOrEmpty(name) && Enum.TryParse(name, out Key key) ? key : Key.None;
            }
        }

        private void OnEnable() => InputSystem.onEvent += OnInputEvent;

        private void OnDisable() => InputSystem.onEvent -= OnInputEvent;

        /// <summary>そのレーンのキーが今押されているか（レーンを光らせる表示用。判定には使わない）。</summary>
        public bool IsHeld(int lane)
        {
            // 専用コントローラーは OS によって別のキーボードとして見えることがあるので、Keyboard.current だけでなく全部を見る
            return MouseLaneInputReader.AnyKeyboardHolds(_laneKeys[lane])
                || (_secondKeys[lane] != Key.None && MouseLaneInputReader.AnyKeyboardHolds(_secondKeys[lane]));
        }

        /// <summary>溜まっている入力を捨てる（やり直しのとき用）。</summary>
        public void Clear() => _buffer.Clear();

        /// <summary>前回呼んでから押されたキーを、押された順に返す。</summary>
        public List<KeyPress> DrainPresses()
        {
            var result = new List<KeyPress>(_buffer);
            _buffer.Clear();
            return result;
        }

        private void OnInputEvent(InputEventPtr eventPtr, InputDevice device)
        {
            if (!(device is Keyboard keyboard)) return;
            if (!eventPtr.IsA<StateEvent>() && !eventPtr.IsA<DeltaStateEvent>()) return;

            for (int lane = 0; lane < _laneKeys.Length; lane++)
            {
                // 同じレーンの 2 つのキーは別々に数える（片方を押したまま、もう片方で叩いても 1 回の入力になる）
                if (WasPressedInEvent(keyboard[_laneKeys[lane]], eventPtr))
                    _buffer.Add(new KeyPress(lane, eventPtr.time));
                if (_secondKeys[lane] != Key.None && WasPressedInEvent(keyboard[_secondKeys[lane]], eventPtr))
                    _buffer.Add(new KeyPress(lane, eventPtr.time));
            }
        }

        private static bool WasPressedInEvent(KeyControl key, InputEventPtr eventPtr)
        {
            // onEvent はイベントが反映される前に呼ばれるので、
            // ReadValue() が「直前の状態」、ReadValueFromEvent が「このイベント後の状態」になる。
            if (!key.ReadValueFromEvent(eventPtr, out float next)) return false;
            bool wasUp = !key.IsValueConsideredPressed(key.ReadValue());
            bool isDown = key.IsValueConsideredPressed(next);
            return wasUp && isDown;
        }
    }
}
