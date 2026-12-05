// Lunar Trails 専用コントローラー：6 キー（S D F / J K L）＋下の 2 ボタン（V / N）＋月球トラックボール（マウス）
// ゲームの設定画面で「クリックの代わりのキー」に V と N を割り当てる。トラックボールはマウスとしてそのまま使える。
#include QMK_KEYBOARD_H

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    [0] = LAYOUT(
        KC_S, KC_D, KC_F,   KC_J, KC_K, KC_L,
        KC_V,               KC_N
    )
};
