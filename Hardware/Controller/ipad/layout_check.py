# 案 A′ の操作部（ボタン・スライダー・親指のバー）の座標を lunar_controller_a.scad の値から出し、
# iPad Pro の画面に原寸で収まるかを確かめる。index.html の配置もこの値と同じ。
import math

group_x, tilt, key_pitch, mid_up, bezel = 78, 12, 37, 5, 33
thumb_off, thumb_rot, thumb_r, thumb_span, thumb_w = (-30, -46), 6, 120, 8, 15
rail_y, rail_len, rail_w = 50, 150, 28

def rot(p, deg):
    a = math.radians(deg)
    return (p[0] * math.cos(a) - p[1] * math.sin(a), p[0] * math.sin(a) + p[1] * math.cos(a))

def at_group(sx, p):
    q = rot(p, -sx * tilt)
    return (sx * group_x + q[0], q[1])

xs, ys = [], []
for sx in (-1, 1):
    for i in (-1, 0, 1):
        c = at_group(sx, (sx * i * key_pitch, mid_up if i == 0 else 0))
        xs += [c[0] - bezel / 2, c[0] + bezel / 2]; ys += [c[1] - bezel / 2, c[1] + bezel / 2]
    for b in range(-thumb_span, thumb_span + 1):
        p = (-thumb_r * math.sin(math.radians(b)), -thumb_r * (1 - math.cos(math.radians(b))))
        p = rot(p, sx * thumb_rot)
        c = at_group(sx, (sx * thumb_off[0] + p[0], thumb_off[1] + p[1]))
        xs += [c[0] - thumb_w / 2, c[0] + thumb_w / 2]; ys += [c[1] - thumb_w / 2, c[1] + thumb_w / 2]
xs += [-rail_len / 2, rail_len / 2]; ys += [rail_y - rail_w / 2, rail_y + rail_w / 2]

w, h = max(xs) - min(xs), max(ys) - min(ys)
print(f"操作部の大きさ: {w:.1f} × {h:.1f} mm")
# iPad Pro は 264ppi、CSS では 1pt = 2px（132pt/inch）
for name, pt in [("13インチ (M4)", (1376, 1032)), ("12.9インチ", (1366, 1024)), ("11インチ (M4)", (1210, 834)), ("11インチ (旧)", (1194, 834))]:
    sw, sh = pt[0] * 25.4 / 132, pt[1] * 25.4 / 132
    print(f"{name}: 画面 {sw:.1f} × {sh:.1f} mm → {'収まる' if w <= sw and h <= sh else '横がはみ出す'}（余り 横 {sw - w:.1f} mm）")
