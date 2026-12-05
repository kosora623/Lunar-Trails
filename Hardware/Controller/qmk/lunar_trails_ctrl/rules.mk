# 月球トラックボール：PMW3360 センサーを SPI で読み、USB マウスとして送る
POINTING_DEVICE_ENABLE = yes
POINTING_DEVICE_DRIVER = pmw3360

# 押した瞬間に送り、離したときだけチャタリングを待つ（音ゲー向けに押下の遅れをなくす）
DEBOUNCE_TYPE = asym_eager_defer_pk
