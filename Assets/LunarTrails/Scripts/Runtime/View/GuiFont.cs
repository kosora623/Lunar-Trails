using UnityEngine;

namespace LunarTrails.Runtime.View
{
    /// <summary>
    /// 仮 UI（OnGUI）の文字を、同梱の日本語フォントで出す。
    /// </summary>
    /// <remarks>
    /// Unity 標準のフォントは、日本語を OS のフォントで補って表示する。
    /// ブラウザ版（WebGL）には補うフォントがないので、日本語が出ない。Linux でも環境によっては出ない。
    /// そのため Resources/Fonts/NotoSansJP-Regular.ttf（SIL Open Font License）があれば、それを使う。
    /// フォントは大きいのでリポジトリに入れず、tools/fetch-japanese-font.sh で置く。なければ Unity 標準のまま。
    /// 各画面の OnGUI の最初で Apply() を呼ぶ。
    /// </remarks>
    public static class GuiFont
    {
        private const string ResourcePath = "Fonts/NotoSansJP-Regular";

        private static Font _font;
        private static bool _loaded;

        /// <summary>OnGUI の中で呼ぶ。GUI.skin のフォントを日本語フォントにする。</summary>
        public static void Apply()
        {
            if (!_loaded)
            {
                _font = Resources.Load<Font>(ResourcePath);
                _loaded = true;
            }
            if (_font != null && GUI.skin.font != _font) GUI.skin.font = _font;
        }
    }
}
