using System;
using System.Collections.Generic;
using LunarTrails.Core.Timing;

namespace LunarTrails.Core.Settings
{
    /// <summary>
    /// プレイヤーが設定画面で変える値。実装計画の「設定（速さ、判定調整、感度、キー配置）」に対応。
    /// </summary>
    /// <remarks>
    /// 保存と読み込みは Runtime の SettingsStore が JSON で行う。フィールド名がそのまま JSON のキーになる。
    /// 保存ファイルを手で書き換えられてもおかしな値にならないよう、読み込んだら必ず Sanitize() を呼ぶ。
    /// </remarks>
    [Serializable]
    public sealed class GameSettings
    {
        public const float MinScrollSpeed = 4f;
        public const float MaxScrollSpeed = 40f;
        public const float MinPixelsPerLane = 100f;
        public const float MaxPixelsPerLane = 3000f;

        /// <summary>キーの初期配置（企画書の決定事項 5：S D F と J K L）。Input System の Key の名前で持つ。</summary>
        public static readonly string[] DefaultLaneKeys = { "S", "D", "F", "J", "K", "L" };

        /// <summary>音ズレ調整（ミリ秒）。+ にすると、遅れて叩いてもちょうどになる。</summary>
        public int offsetMs;

        /// <summary>ノーツの流れる速さ（1 秒に進む距離）</summary>
        public float scrollSpeed = 16f;

        /// <summary>マウス感度：カーソルがマウスレーンの端から端まで動くのに必要なマウスの移動量（ピクセル）。小さいほど敏感。</summary>
        public float pixelsPerLane = 500f;

        /// <summary>6 つのキーレーンのキー（左から）。キー 1（必ずある）。</summary>
        public string[] laneKeys = (string[])DefaultLaneKeys.Clone();

        /// <summary>
        /// 6 つのキーレーンの 2 つ目のキー（左から）。空文字なら割り当てなし。
        /// 1 つのレーンを 2 本の指で交互に叩けるようにするためのもの（初期設定はなし）。
        /// </summary>
        /// <remarks>JsonUtility は配列の配列を保存できないので、キー 1 とは別の配列で持つ。</remarks>
        public string[] laneKeys2 = NoSecondKeys();

        /// <summary>
        /// マウスのクリックの代わりに使えるキー（空文字ならなし。初期設定はなし）。
        /// 押すとクリック、押し続けるとボタンを押したまま（トレイル）と同じ扱いになる。
        /// マウスを左手で持ったときに、右手のキーでクリックできるようにするためのもの。
        /// </summary>
        public string clickKey = "";

        /// <summary>
        /// クリックの代わりに使える 2 つ目のキー（空文字ならなし。初期設定はなし）。
        /// 専用コントローラーの下の 2 ボタンのように、左右どちらの手でもクリックできるようにするためのもの。
        /// </summary>
        public string clickKey2 = "";

        /// <summary>
        /// スライダー（専用コントローラーのつまみ。ジョイスティック・ゲームパッドの横軸）でマウスレーンのカーソルを動かすか（初期設定はオフ）。
        /// オンでも、スライダーがつながっていなければマウスで動かす。
        /// </summary>
        public bool sliderEnabled;

        /// <summary>スライダーの向きを逆にするか（右に動かすとカーソルが左へ動く）。</summary>
        public bool sliderInvert;

        /// <summary>
        /// 値を正しい範囲に直す。キー 1 の配置がおかしい（数が違う、空、重複）ときはキー 1・2 とも初期配置に戻す。
        /// キー 2 は、数が違えば全部なしにし、ほかで使われているキーと重なるものは外す。
        /// </summary>
        public void Sanitize()
        {
            offsetMs = Math.Max(PlayerOffset.MinMs, Math.Min(PlayerOffset.MaxMs, offsetMs));
            scrollSpeed = Clamp(scrollSpeed, MinScrollSpeed, MaxScrollSpeed, 16f);
            pixelsPerLane = Clamp(pixelsPerLane, MinPixelsPerLane, MaxPixelsPerLane, 500f);

            if (!IsValidKeys(laneKeys))
            {
                laneKeys = (string[])DefaultLaneKeys.Clone();
                laneKeys2 = NoSecondKeys();
            }

            if (laneKeys2 == null || laneKeys2.Length != DefaultLaneKeys.Length) laneKeys2 = NoSecondKeys();
            var used = new HashSet<string>(laneKeys);
            for (int lane = 0; lane < laneKeys2.Length; lane++)
            {
                if (laneKeys2[lane] == null || !used.Add(laneKeys2[lane])) laneKeys2[lane] = "";
            }
            if (clickKey == null || used.Contains(clickKey)) clickKey = "";
            if (clickKey2 == null || used.Contains(clickKey2) || (clickKey2.Length > 0 && clickKey2 == clickKey)) clickKey2 = "";
        }

        /// <summary>レーン lane に割り当てられているキー（キー 1、あればキー 2）。</summary>
        public IEnumerable<string> KeysOf(int lane)
        {
            yield return laneKeys[lane];
            if (!string.IsNullOrEmpty(laneKeys2[lane])) yield return laneKeys2[lane];
        }

        /// <summary>
        /// レーン lane のキー 1 を key に変える。別の場所で同じキーを使っていたら、そこと入れ替える（重複を作らない）。
        /// </summary>
        public bool SetLaneKey(int lane, string key) => SetLaneKey(lane, 0, key);

        /// <summary>
        /// レーン lane のキー（slot 0 = キー 1、1 = キー 2）を key に変える。
        /// 別の場所で同じキーを使っていたら、そこと入れ替える（重複を作らない）。
        /// 入れ替えるとどこかのキー 1 が空になってしまうとき（空のキー 2 に、別のレーンのキー 1 を割り当てる）は、
        /// 何も変えずに false を返す。
        /// </summary>
        public bool SetLaneKey(int lane, int slot, string key)
        {
            if (lane < 0 || lane >= laneKeys.Length || slot < 0 || slot > 1 || string.IsNullOrEmpty(key)) return false;
            string[] target = slot == 0 ? laneKeys : laneKeys2;
            string old = target[lane];

            int otherLane = Array.IndexOf(laneKeys, key);
            if (otherLane >= 0 && !(slot == 0 && otherLane == lane))
            {
                if (string.IsNullOrEmpty(old)) return false;
                laneKeys[otherLane] = old;
            }
            else
            {
                otherLane = Array.IndexOf(laneKeys2, key);
                if (otherLane >= 0 && !(slot == 1 && otherLane == lane)) laneKeys2[otherLane] = old ?? "";
            }
            target[lane] = key;
            if (clickKey == key) clickKey = ""; // クリックの代わりのキーと重ならないようにする
            if (clickKey2 == key) clickKey2 = "";
            return true;
        }

        /// <summary>
        /// クリックの代わりのキーを key にする（空文字で外す）。レーンで使っているキーなら何も変えずに false を返す。
        /// </summary>
        public bool SetClickKey(string key) => SetClickKey(0, key);

        /// <summary>
        /// クリックの代わりのキー（slot 0 = 1 つ目、1 = 2 つ目）を key にする（空文字で外す）。
        /// レーンで使っているキーなら何も変えずに false を返す。もう片方と同じキーなら、そことは入れ替える。
        /// </summary>
        public bool SetClickKey(int slot, string key)
        {
            key ??= "";
            if (slot < 0 || slot > 1) return false;
            if (key.Length > 0 && (Array.IndexOf(laneKeys, key) >= 0 || Array.IndexOf(laneKeys2, key) >= 0)) return false;
            string old = slot == 0 ? clickKey : clickKey2;
            if (slot == 0)
            {
                if (key.Length > 0 && clickKey2 == key) clickKey2 = old ?? "";
                clickKey = key;
            }
            else
            {
                if (key.Length > 0 && clickKey == key) clickKey = old ?? "";
                clickKey2 = key;
            }
            return true;
        }

        /// <summary>クリックの代わりのキー（割り当てのあるものだけ）。</summary>
        public IEnumerable<string> ClickKeys()
        {
            if (!string.IsNullOrEmpty(clickKey)) yield return clickKey;
            if (!string.IsNullOrEmpty(clickKey2)) yield return clickKey2;
        }

        /// <summary>レーン lane のキー 2 を外す。</summary>
        public void ClearSecondKey(int lane)
        {
            if (lane >= 0 && lane < laneKeys2.Length) laneKeys2[lane] = "";
        }

        public GameSettings Clone()
        {
            var copy = (GameSettings)MemberwiseClone();
            copy.laneKeys = (string[])laneKeys.Clone();
            copy.laneKeys2 = (string[])laneKeys2.Clone();
            return copy;
        }

        private static string[] NoSecondKeys()
        {
            var keys = new string[DefaultLaneKeys.Length];
            for (int i = 0; i < keys.Length; i++) keys[i] = "";
            return keys;
        }

        private static float Clamp(float value, float min, float max, float fallback)
        {
            if (float.IsNaN(value) || float.IsInfinity(value)) return fallback;
            return Math.Max(min, Math.Min(max, value));
        }

        private static bool IsValidKeys(string[] keys)
        {
            if (keys == null || keys.Length != DefaultLaneKeys.Length) return false;
            var seen = new HashSet<string>();
            foreach (var k in keys)
            {
                if (string.IsNullOrEmpty(k) || !seen.Add(k)) return false;
            }
            return true;
        }
    }
}
