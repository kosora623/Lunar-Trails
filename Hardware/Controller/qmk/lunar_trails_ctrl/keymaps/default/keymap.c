// Lunar Trails 専用コントローラー（A 案）
//   6 キー：S D F / J K L
//   親指バー（左・右）：V / N。ゲームの設定画面で「クリックの代わりのキー」に V と N を割り当てる
//   つまみの上を押す：マウスの左クリック（設定なしでそのままクリックになる）
//   つまみを滑らせる：ジョイスティックの横軸。ゲームの設定画面で「スライダーでカーソルを動かす」をオンにする
#include QMK_KEYBOARD_H

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    [0] = LAYOUT(
        KC_S, KC_D, KC_F,   KC_J, KC_K, KC_L,
        KC_V,               KC_N,
        MS_BTN1
    )
};

// JOYSTICK_AXIS_IN(ピン, 左端の値, 真ん中の値, 右端の値)
// 値は ADC の生の読み（0〜1023）。つまみを左端・真ん中・右端に置いたときの値に合わせる（README の「スライダーの調整」）。
// 端の少し手前で端になるように、左端と右端は 10 ほど内側にしてある。
// 左右が逆なら、左端と右端の値を入れ替える（ゲーム側の「スライダーの向き」でも直せる）。
joystick_config_t joystick_axes[JOYSTICK_AXIS_COUNT] = {
    JOYSTICK_AXIS_IN(GP26, 10, 512, 1013),
    JOYSTICK_AXIS_VIRTUAL,
};
