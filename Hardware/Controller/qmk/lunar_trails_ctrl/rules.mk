# レーンのスライダー（100mm スライドボリュームを ADC で読む）を USB ジョイスティックの横軸として送る
JOYSTICK_ENABLE = yes
JOYSTICK_DRIVER = analog

# 押した瞬間に送り、離したときだけチャタリングを待つ（音ゲー向けに押下の遅れをなくす）
DEBOUNCE_TYPE = asym_eager_defer_pk
