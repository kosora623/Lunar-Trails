#pragma once

// PMW3360 を Pico の SPI0 につなぐ
#define SPI_DRIVER SPID0
#define SPI_SCK_PIN GP18
#define SPI_MOSI_PIN GP19
#define SPI_MISO_PIN GP16
#define PMW33XX_CS_PIN GP17

// センサーの感度。大きいほど少し転がしただけで動く（ゲーム側の「マウス感度」でも合わせられる）
#define PMW33XX_CPI 800

// ボールを転がした向きとカーソルの向きが合わないときは、ここで回す・反転する
// #define POINTING_DEVICE_ROTATION_90
// #define POINTING_DEVICE_INVERT_X
