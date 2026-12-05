// Lunar Trails 専用コントローラー：見た目の検討用のラフ案（印刷用ではない）
//   concept = "angled"（ハの字）/ "split"（3 分割）/ "slim"（薄型）/ "glow"（光る軌道）
concept = "angled";

$fn = 64;
cream = [0.93, 0.91, 0.82];
dark = [0.22, 0.24, 0.31];
metal = [0.72, 0.74, 0.78];
glow = [0.35, 0.85, 1.0];

module keycap(h = 8, c = "white") color(c) translate([-9, -9, 0]) hull() {
    translate([0.5, 0.5, 0]) cube([17, 17, 0.1]);
    translate([1.8, 1.8, h - 0.1]) cube([14.4, 14.4, 0.1]);
}

// 押せるマウス型つまみ：下が台、上半分が押せるカバー（継ぎ目の線）
module mouse_knob(w = 36, l = 50, h = 18) {
    split = h * 0.42;
    module body() intersection() {
        scale([w / 2, l / 2, h]) sphere(r = 1, $fn = 96);
        translate([-w, -l, 0]) cube([2 * w, 2 * l, h + 1]);
    }
    color(dark) intersection() { body(); translate([-w, -l, 0]) cube([2 * w, 2 * l, split]); }
    color(cream) intersection() { body(); translate([-w, -l, split + 0.8]) cube([2 * w, 2 * l, h]); }
}

module thumb_bar(len = 44, w = 16, h = 5, ang = 0) color(cream) rotate([0, 0, ang])
    hull() for (x = [-len / 2 + w / 2, len / 2 - w / 2]) translate([x, 0, 0]) cylinder(d = w, h = h);

module rbox(w, d, h, r = 6) hull() for (x = [-w / 2 + r, w / 2 - r], y = [-d / 2 + r, d / 2 - r]) translate([x, y, 0]) cylinder(r = r, h = h);

// ---- ハの字：左右のキーと親指バーを手首の自然な角度（12°）に傾け、手前に手のひらを置く台 ----
module angled() {
    H = 30; tilt = 12;
    color(dark) hull() {
        translate([0, 30, 0]) rbox(200, 70, H, 12);
        translate([0, -40, 0]) rbox(170, 60, H - 8, 20);
    }
    // 手のひらを置く台（ゆるい傾斜）
    for (s = [-1, 1]) color([0.3, 0.32, 0.4]) translate([s * 50, -52, H - 8]) scale([1, 0.6, 0.12]) sphere(r = 34, $fn = 96);
    color([0.12, 0.13, 0.18]) translate([0, 48, H]) rbox(150, 34, 0.6, 17);
    color([0.05, 0.05, 0.07]) translate([-50, 46.5, H + 0.1]) cube([100, 3, 0.6]);
    translate([22, 48, H + 0.05]) mouse_knob(34, 44, 16);
    for (s = [-1, 1]) translate([s * 50, 8, H + 0.05]) rotate([0, 0, -s * tilt]) {
        for (i = [-1 : 1]) translate([s * i * 22, i == 0 ? 3 : 0, 0]) keycap(); // 中指の位置を少し奥へ
        translate([-s * 14, -26, 0]) thumb_bar(42, 15, 5, s * 6);
    }
}

// ---- 3 分割：左右の手元と、真ん中のつまみの台。磁石でつなぐ／好きな幅に離して置ける ----
module split() {
    H = 28;
    for (s = [-1, 1]) translate([s * 118, 0, 0]) {
        color(dark) rbox(84, 96, H, 10);
        for (i = [0 : 2]) translate([s * (-22 + i * 22), 14, H + 0.05]) keycap();
        translate([s * -6, -22, H + 0.05]) thumb_bar(42, 15, 5, s * -8);
        color(glow) translate([s * -42, 0, H - 6]) cube([1, 40, 3], center = true); // 磁石の位置の目印
    }
    color(dark) rbox(150, 70, H - 4, 10);
    color([0.12, 0.13, 0.18]) translate([0, 4, H - 4.5]) rbox(130, 46, 1, 22);
    color([0.05, 0.05, 0.07]) translate([-50, 2, H - 4.4]) cube([100, 4, 1]);
    translate([18, 4, H - 3.4]) mouse_knob(34, 46, 17);
}

// ---- 薄型：ロープロファイルのキー（Kailh Choc）で厚さ 18mm。アルミ風の天板 ----
module slim() {
    H = 14;
    color(metal) rbox(200, 118, H, 8);
    color([0.85, 0.86, 0.9]) translate([0, 0, H]) rbox(196, 114, 1, 7);
    color([0.3, 0.31, 0.35]) translate([0, 34, H + 0.6]) rbox(160, 30, 0.6, 15);
    color([0.1, 0.1, 0.12]) translate([-52, 32.5, H + 0.7]) cube([104, 3, 0.6]);
    // 平たい月のつまみ
    translate([22, 34, H + 1]) mouse_knob(32, 42, 11);
    for (s = [-1, 1], i = [0 : 2]) translate([s * (30 + i * 20), -6, H + 1]) keycap(3.5, [0.95, 0.95, 0.96]);
    for (s = [-1, 1]) translate([s * 30, -36, H + 1]) thumb_bar(46, 14, 2.5, s * -6);
}

// ---- 光る軌道：レーンを半透明にして下に LED。つまみの位置と押したキーが光る ----
module glow_concept() {
    H = 34;
    color(dark) rbox(178, 132, H, 8);
    // 半透明のレーン
    color([glow[0], glow[1], glow[2], 0.35]) translate([0, 44, H - 2]) rbox(150, 50, 2.2, 25);
    // つまみの周りだけ強く光る
    color(glow) translate([22, 44, H - 1.9]) scale([1, 0.55, 1]) cylinder(d = 60, h = 2.25);
    color([0.05, 0.05, 0.07]) translate([-52, 42, H + 0.1]) cube([104, 4, 0.5]);
    translate([22, 44, H + 0.3]) mouse_knob();
    for (s = [-1, 1], i = [0 : 2]) {
        x = s * (24 + i * 22);
        lit = (s == -1 && i == 1) || (s == 1 && i == 0); // 押されているキー
        translate([x, 0, H + 0.05]) keycap(8, lit ? glow : [0.9, 0.92, 0.95, 0.85]);
    }
    for (s = [-1, 1]) translate([s * 30, -32, H + 0.05]) thumb_bar(44, 16, 5, 0);
}

if (concept == "angled") angled();
else if (concept == "split") split();
else if (concept == "slim") slim();
else glow_concept();
