using System;
using System.Collections.Generic;
using LunarTrails.Core.Settings;
using UnityEngine;
using UnityEngine.InputSystem;
using UnityEngine.InputSystem.Controls;

namespace LunarTrails.Runtime.Settings
{
    /// <summary>
    /// 設定画面の中身（項目の選択、値の変更、キーの割り当て）。キーボードで操作し、表示用の文字を返す。
    /// 試作の PrototypeMenu と、本番の流れの SettingsScreen の両方から使う。
    /// </summary>
    /// <remarks>
    /// ↑↓ で項目、←→ で値（Shift で大きく）、キー配置は Enter を押してから割り当てたいキーを押す。
    /// キーは 1 レーンに 2 つまで割り当てられる。キーの行では ←→ でキー 1 とキー 2 を選び、Delete（Backspace）でキー 2 を外す。
    /// クリックの代わりのキーも 2 つまで。←→ で 1 つ目と 2 つ目を選び、Delete で選んでいる方を外す。
    /// レバー（専用コントローラーなど）の行は ←→ でオン・オフ、向きの行は ←→ で通常・逆を切り替える。
    /// 値は変えるたびに反映して保存する。
    /// </remarks>
    public sealed class SettingsPanel
    {
        // 項目（並び順）
        private const int ItemOffset = 0;
        private const int ItemScrollSpeed = 1;
        private const int ItemSensitivity = 2;
        private const int ItemFirstKey = 3;
        private const int ItemClickKey = ItemFirstKey + 6;
        private const int ItemLever = ItemClickKey + 1;
        private const int ItemLeverInvert = ItemLever + 1;
        private const int ItemReset = ItemLeverInvert + 1;
        private const int ItemCount = ItemReset + 1;

        private readonly Func<GameSettings> _current;
        private readonly Action<GameSettings> _apply;

        private int _index;
        private int _slot;                 // キーの行で選んでいるのがキー 1（0）かキー 2（1）か
        private int _rebindingLane = -1;   // キーの割り当て待ちのレーン（-1 なら待っていない、ClickKeyLane ならクリックの代わりのキー）
        private const int ClickKeyLane = 6;
        private string _notice;            // 割り当てられなかったときの一言
        private int _rebindStartFrame;     // 割り当てを始めた Enter 自体を割り当てないため

        /// <param name="current">今の設定を返す</param>
        /// <param name="apply">変えた設定をゲームに反映する（保存はこのクラスがする）</param>
        public SettingsPanel(Func<GameSettings> current, Action<GameSettings> apply)
        {
            _current = current;
            _apply = apply;
        }

        /// <summary>キーの割り当て待ちか（このときの Esc は「閉じる」ではなく「取り消し」）</summary>
        public bool IsRebinding => _rebindingLane >= 0;

        /// <summary>開き直したときに、選択を先頭に戻す。</summary>
        public void ResetSelection()
        {
            _index = 0;
            _slot = 0;
            _rebindingLane = -1;
            _notice = null;
        }

        private bool OnKeyRow => _index >= ItemFirstKey && _index < ItemFirstKey + 6;

        /// <summary>1 フレーム分の操作を処理する。閉じる操作（Esc か Tab）をしたら true。</summary>
        public bool HandleInput(Keyboard keyboard)
        {
            var settings = _current();

            if (IsRebinding)
            {
                if (Time.frameCount <= _rebindStartFrame) return false;
                // 割り当て待ち：Esc で取り消し、それ以外のキーを押したらそのキーにする
                if (keyboard.escapeKey.wasPressedThisFrame)
                {
                    _rebindingLane = -1;
                    return false;
                }
                foreach (KeyControl key in keyboard.allKeys)
                {
                    if (key == null || !key.wasPressedThisFrame) continue;
                    string name = key.keyCode.ToString();
                    if (_rebindingLane == ClickKeyLane)
                    {
                        if (settings.SetClickKey(_slot, name)) Commit(settings);
                        else _notice = $"{name} はレーンのキーに使っているので、クリックの代わりのキーにはできません";
                    }
                    else if (settings.SetLaneKey(_rebindingLane, _slot, name))
                        Commit(settings);
                    else
                        _notice = $"{name} はほかのレーンのキー 1 なので、空いているキー 2 には割り当てられません（先にキー 1 同士で入れ替えてください）";
                    _rebindingLane = -1;
                    return false;
                }
                return false;
            }

            if (keyboard.escapeKey.wasPressedThisFrame || keyboard.tabKey.wasPressedThisFrame) return true;

            if (keyboard.anyKey.wasPressedThisFrame) _notice = null;
            if (keyboard.upArrowKey.wasPressedThisFrame) _index = (_index - 1 + ItemCount) % ItemCount;
            if (keyboard.downArrowKey.wasPressedThisFrame) _index = (_index + 1) % ItemCount;

            int direction = 0;
            if (keyboard.leftArrowKey.wasPressedThisFrame) direction = -1;
            if (keyboard.rightArrowKey.wasPressedThisFrame) direction = +1;
            bool big = keyboard.shiftKey.isPressed;
            bool enter = keyboard.enterKey.wasPressedThisFrame || keyboard.numpadEnterKey.wasPressedThisFrame;

            if (direction != 0 && (OnKeyRow || _index == ItemClickKey))
            {
                _slot = direction < 0 ? 0 : 1;
            }
            else if (direction != 0)
            {
                switch (_index)
                {
                    case ItemOffset: settings.offsetMs += direction * (big ? 10 : 1); break;
                    case ItemScrollSpeed: settings.scrollSpeed += direction * (big ? 5f : 1f); break;
                    case ItemSensitivity: settings.pixelsPerLane += direction * (big ? 100f : 25f); break;
                    case ItemLever: settings.leverEnabled = !settings.leverEnabled; break;
                    case ItemLeverInvert: settings.leverInvert = !settings.leverInvert; break;
                }
                Commit(settings);
            }

            if (enter)
            {
                if (OnKeyRow)
                {
                    _rebindingLane = _index - ItemFirstKey;
                    _rebindStartFrame = Time.frameCount;
                }
                else if (_index == ItemClickKey)
                {
                    _rebindingLane = ClickKeyLane;
                    _rebindStartFrame = Time.frameCount;
                }
                else if (_index == ItemReset)
                {
                    Commit(new GameSettings());
                }
            }
            if (OnKeyRow && (keyboard.deleteKey.wasPressedThisFrame || keyboard.backspaceKey.wasPressedThisFrame))
            {
                settings.ClearSecondKey(_index - ItemFirstKey);
                Commit(settings);
            }
            if (_index == ItemClickKey && (keyboard.deleteKey.wasPressedThisFrame || keyboard.backspaceKey.wasPressedThisFrame))
            {
                settings.SetClickKey(_slot, "");
                Commit(settings);
            }
            return false;
        }

        // 値を正しい範囲に直してから、反映して保存する
        private void Commit(GameSettings settings)
        {
            settings.Sanitize();
            _apply(settings);
            SettingsStore.Save(settings);
        }

        /// <summary>表示用の文字（OnGUI のリッチテキスト）。見出しと操作説明は含まない。</summary>
        public string Text()
        {
            var s = _current();
            string Row(int index, string label, string value)
            {
                string mark = index == _index ? "▶" : "　";
                return $"{mark} {label}: {value}";
            }

            var lines = new List<string>
            {
                Row(ItemOffset, "オフセット", $"{s.offsetMs:+0;-0;0}ms（+ にすると、遅れて叩いてもちょうどになる）"),
                Row(ItemScrollSpeed, "ノーツの速さ", $"{s.scrollSpeed:0}"),
                Row(ItemSensitivity, "マウス感度", $"{s.pixelsPerLane:0}（レーンの端から端までのマウス移動量。小さいほど敏感）"),
            };
            for (int lane = 0; lane < 6; lane++)
            {
                string value;
                if (_rebindingLane == lane)
                {
                    value = $"<b>キー {_slot + 1} に割り当てたいキーを押してください（Esc で取り消し）</b>";
                }
                else
                {
                    bool selected = ItemFirstKey + lane == _index;
                    string second = string.IsNullOrEmpty(s.laneKeys2[lane]) ? "なし" : s.laneKeys2[lane];
                    value = $"{Slot(s.laneKeys[lane], selected && _slot == 0)}　/　{Slot(second, selected && _slot == 1)}";
                }
                lines.Add(Row(ItemFirstKey + lane, $"レーン {lane + 1} のキー", value));
            }
            string clickValue;
            if (_rebindingLane == ClickKeyLane)
            {
                clickValue = $"<b>{_slot + 1} つ目に割り当てたいキーを押してください（Esc で取り消し）</b>";
            }
            else
            {
                bool selected = _index == ItemClickKey;
                string first = string.IsNullOrEmpty(s.clickKey) ? "なし" : s.clickKey;
                string second = string.IsNullOrEmpty(s.clickKey2) ? "なし" : s.clickKey2;
                clickValue = $"{Slot(first, selected && _slot == 0)}　/　{Slot(second, selected && _slot == 1)}（Enter で割り当て、Delete で外す）";
            }
            lines.Add(Row(ItemClickKey, "クリックの代わりのキー", clickValue));
            lines.Add(Row(ItemLever, "レバーでカーソルを動かす",
                (s.leverEnabled ? "オン" : "オフ") + $"（つながっているレバー：{LeverName()}）"));
            lines.Add(Row(ItemLeverInvert, "レバーの向き", s.leverInvert ? "逆" : "通常"));
            lines.Add(Row(ItemReset, "初期設定に戻す", "Enter"));
            if (_notice != null) lines.Add($"\n{_notice}");
            return string.Join("\n", lines);
        }

        // レバーとして読むデバイスの名前（MouseLaneInputReader と同じ順で探す）
        private static string LeverName()
        {
            if (Joystick.current != null) return Joystick.current.displayName;
            if (Gamepad.current != null) return Gamepad.current.displayName;
            return "なし";
        }

        // 選んでいるキーを [ ] で囲む
        private static string Slot(string key, bool selected) => selected ? $"<b>[{key}]</b>" : $" {key} ";

        /// <summary>操作説明の 1 行</summary>
        public const string HelpText = "↑↓: 項目　←→: 値を変える／キー 1・2 を選ぶ（Shift で大きく）　Enter: キーの割り当て　Delete: キー 2／クリックの代わりのキーを外す　Esc / Tab: 戻る";
    }
}
