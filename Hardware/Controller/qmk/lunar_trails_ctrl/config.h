#pragma once

// レバー：X 軸 1 本だけ使う。Y 軸は「スティック」として認識させるために置いてあり、常に真ん中（0）。
#define JOYSTICK_AXIS_COUNT 2
#define JOYSTICK_BUTTON_COUNT 0
// 8 ビット（-127〜+127）。レーン幅に対して十分細かい
#define JOYSTICK_AXIS_RESOLUTION 8
