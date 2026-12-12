#pragma once

// スライダー：X 軸 1 本だけ使う。Y 軸は「スティック」として認識させるために置いてあり、常に真ん中（0）。
#define JOYSTICK_AXIS_COUNT 2
#define JOYSTICK_BUTTON_COUNT 0
// 10 ビット（-511〜+511）。レーンの端から端までを 1000 段階くらいで送る
#define JOYSTICK_AXIS_RESOLUTION 10
