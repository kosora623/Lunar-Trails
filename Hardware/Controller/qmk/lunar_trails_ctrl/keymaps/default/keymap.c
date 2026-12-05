// Lunar Trails 専用コントローラー：6 キー（S D F / J K L）＋下の 2 ボタン（V / N）＋レバー（ジョイスティックの X 軸）
// ゲームの設定画面で「クリックの代わりのキー」に V と N を割り当て、「レバーでカーソルを動かす」をオンにする。
#include QMK_KEYBOARD_H

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    [0] = LAYOUT(
        KC_S, KC_D, KC_F,   KC_J, KC_K, KC_L,
        KC_V,               KC_N
    )
};

// JOYSTICK_AXIS_IN(ピン, 左端の値, 真ん中の値, 右端の値)
// 値は ADC の生の読み（0〜1023）。レバーを左端・真ん中・右端に置いたときの値に合わせる（README の「レバーの調整」）。
// 左右が逆なら、左端と右端の値を入れ替える（ゲーム側の「レバーの向き」でも直せる）。
joystick_config_t joystick_axes[JOYSTICK_AXIS_COUNT] = {
    JOYSTICK_AXIS_IN(GP26, 376, 512, 648),
    JOYSTICK_AXIS_VIRTUAL,
};
