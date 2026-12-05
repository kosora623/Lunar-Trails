// Lunar Trails 専用コントローラー：見た目の検討用のラフ案（印刷用ではない）
//   concept = "lunatore"（A をルナトレらしく）/ "angled"（ハの字）/ "split"（3 分割）/ "slim"（薄型）/ "glow"（光る軌道）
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

// ---- A をルナトレらしく：宇宙の黒い本体、奥の縁は月の輪郭の弧、つまみの後ろに光の軌跡（トレイル） ----
space = [0.07, 0.08, 0.13];
pearl = [0.95, 0.94, 0.9];
regolith = [0.52, 0.53, 0.58];
trail = [0.45, 0.88, 1.0];

module lunatore_2d() {
    // 手前は手のひらの台、奥は大きな円（月の縁）で切る
    intersection() {
        hull() {
            translate([0, 30]) offset(r = 14) square([206 - 28, 74 - 28], center = true);
            translate([0, -42]) offset(r = 24) square([176 - 48, 60 - 48], center = true);
        }
        translate([0, -260]) circle(r = 340, $fn = 400);
    }
}
module lunatore_outline(H) linear_extrude(height = H) lunatore_2d();

module luna_knob_body() intersection() { scale([16, 19, 12]) sphere(r = 1, $fn = 120); translate([-40, -40, 0]) cube([80, 80, 20]); }

module lunatore() {
    H = 30; tilt = 12; knob_x = 24; rail_y = 48;
    color(space) lunatore_outline(H);
    // 天板のふちに細い光の線（軌道）
    color(trail) translate([0, 0, H + 0.02]) linear_extrude(height = 0.3) difference() {
        lunatore_2d();
        offset(r = -1.2) lunatore_2d();
    }
    // 手のひらの台：月面の色、浅いクレーター
    for (sx = [-1, 1]) translate([sx * 50, -50, H - 2.2]) color(regolith) difference() {
        scale([1, 0.62, 0.13]) sphere(r = 36, $fn = 96);
        for (c = [[sx * 8, 6, 3.4, 7], [-sx * 12, -4, 3.6, 5], [sx * 18, -9, 3.3, 3.5], [-sx * 2, -12, 3.5, 4]])
            translate([c[0], c[1], c[2] + c[3] * 0.85]) sphere(r = c[3], $fn = 48);
    }
    // レーン：黒い溝に、つまみの通ったあとが光の軌跡として残る
    color([0.02, 0.02, 0.04]) translate([0, rail_y, H - 0.4]) rbox(156, 30, 0.8, 15);
    for (i = [0 : 15]) {
        x0 = knob_x - 6 - i * 4.2;
        if (x0 > -60) color([trail[0], trail[1], trail[2], 1 - i / 16]) translate([x0 - 4.2, rail_y - 4, H + 0.45]) cube([4.4, 8, 0.3]);
    }
    color([0.3, 0.33, 0.4]) translate([-52, rail_y - 0.6, H + 0.42]) cube([104, 1.2, 0.2]);
    translate([knob_x, rail_y, H + 0.45]) {
        // つまみ：満月のような真珠色、上半分が押せる
        split = 12 * 0.42;
        color(space) render() intersection() { luna_knob_body(); translate([-40, -40, 0]) cube([80, 80, split]); }
        color(trail) render() intersection() { luna_knob_body(); translate([-40, -40, split]) cube([80, 80, 1.4]); }
        color(pearl) render() intersection() { luna_knob_body(); translate([-40, -40, split + 1.4]) cube([80, 80, 20]); }
    }
    // キー：黒いキャップの上面だけ淡く光る（押したキーは強く）
    for (sx = [-1, 1]) translate([sx * 52, 8, H + 0.05]) rotate([0, 0, -sx * tilt]) {
        for (i = [-1 : 1]) translate([sx * i * 22, i == 0 ? 3 : 0, 0]) {
            keycap(8, [0.14, 0.16, 0.24]);
            lit = (sx == 1 && i == -1);
            color(lit ? trail : [0.55, 0.62, 0.78]) translate([-7, -7, 8]) cube([14, 14, 0.3]);
        }
        // 親指バー：三日月の弧のようにゆるく反った、真珠色のバー
        translate([-sx * 14, -27, 0]) rotate([0, 0, sx * 6]) color(pearl)
            for (a = [-8 : 2 : 6]) hull() for (b = [a, a + 2]) translate([0, -120, 0]) rotate([0, 0, 90 + b]) translate([120, 0, 0]) cylinder(d = 15, h = 5);
    }
    // ロゴ
    color(pearl) translate([0, -71.6, H / 2 - 3]) rotate([90, 0, 0]) linear_extrude(height = 0.6)
        text("LUNAR TRAILS", size = 5.2, font = "Noto Sans CJK JP:style=Bold", halign = "center", spacing = 1.35);
}

// ---- ルナトレ風の別案で共通：ハの字のキーと親指バー ----
module luna_keys(H, cap, top, lit_top, bar, lit = [1, -1], tilt = 12) {
    for (sx = [-1, 1]) translate([sx * 52, 8, H + 0.05]) rotate([0, 0, -sx * tilt]) {
        for (i = [-1 : 1]) translate([sx * i * 22, i == 0 ? 3 : 0, 0]) {
            keycap(8, cap);
            color(sx == lit[0] && i == lit[1] ? lit_top : top) translate([-7, -7, 8]) cube([14, 14, 0.3]);
        }
        translate([-sx * 14, -27, 0]) rotate([0, 0, sx * 6]) color(bar)
            for (a = [-8 : 2 : 6]) hull() for (b = [a, a + 2]) translate([0, -120, 0]) rotate([0, 0, 90 + b]) translate([120, 0, 0]) cylinder(d = 15, h = 5);
    }
}
module moon_phase(r, k, c_lit, c_dark) {
    // k = -1（新月）〜 0（半月）〜 1（満月）。右側が光る
    color(c_dark) linear_extrude(height = 0.3) circle(r = r);
    color(c_lit) linear_extrude(height = 0.4) intersection() {
        circle(r = r);
        if (k >= 0) union() { translate([0, -r]) square([r, 2 * r]); scale([k + 0.001, 1]) circle(r = r); }
        else difference() { translate([0, -r]) square([r, 2 * r]); scale([-k, 1]) circle(r = r); }
    }
}

// ---- B. 満ち欠け：真珠色の明るい本体。キーの上に月の満ち欠け、つまみは「新月」 ----
module phase() {
    H = 30; rail_y = 48; knob_x = -18;
    color(pearl) lunatore_outline(H);
    color([0.82, 0.81, 0.78]) translate([0, 0, H + 0.02]) linear_extrude(height = 0.3) difference() { lunatore_2d(); offset(r = -1.6) lunatore_2d(); }
    // レーン：紺色の細い溝
    color([0.2, 0.22, 0.3]) translate([0, rail_y, H - 0.4]) rbox(150, 26, 0.8, 13);
    color([0.5, 0.52, 0.6]) translate([-52, rail_y - 0.6, H + 0.42]) cube([104, 1.2, 0.2]);
    // つまみ＝新月（紺色）、継ぎ目は細い光の輪（コロナ）
    translate([knob_x, rail_y, H + 0.45]) {
        color([0.12, 0.14, 0.24]) luna_knob_body();
        color(pearl) translate([0, 0, 0.6]) scale([16.4, 19.4, 1]) cylinder(r = 1, h = 0.8, $fn = 96);
    }
    luna_keys(H, [0.15, 0.17, 0.27], [0.24, 0.27, 0.4], [0.95, 0.85, 0.45], [0.15, 0.17, 0.27]);
    // 6 つのキーの奥に、左から右へ月が満ちていく印
    ks = [-1, -1, -1, 1, 1, 1]; ki = [1, 0, -1, -1, 0, 1];
    for (n = [0 : 5]) let(sx = ks[n], i = ki[n])
        translate([sx * 52, 8, H + 0.1]) rotate([0, 0, -sx * 12]) translate([sx * i * 22, (i == 0 ? 3 : 0) + 17, 0])
            moon_phase(4, -1 + n * 0.4, [0.95, 0.85, 0.45], [0.25, 0.27, 0.36]);
    // パームレスト：つるっとした紺色
    for (sx = [-1, 1]) translate([sx * 50, -50, H - 2.2]) color([0.15, 0.17, 0.27]) scale([1, 0.62, 0.13]) sphere(r = 36, $fn = 96);
    color([0.15, 0.17, 0.27]) translate([0, -71.6, H / 2 - 3]) rotate([90, 0, 0]) linear_extrude(height = 0.6)
        text("LUNAR TRAILS", size = 5.2, font = "Noto Sans CJK JP:style=Bold", halign = "center", spacing = 1.35);
}

// ---- C. 日食：真っ黒な本体の奥に、金色のコロナの輪。キーとつまみは光の輪だけ ----
module eclipse() {
    H = 30; rail_y = 48; knob_x = 10; gold = [1.0, 0.78, 0.38]; ink = [0.035, 0.035, 0.05];
    color(ink) lunatore_outline(H);
    // 手のあいだの空いた場所に、日食の輪（コロナ）
    translate([0, -10, H + 0.03]) {
        color([gold[0], gold[1], gold[2], 0.3]) linear_extrude(height = 0.3) difference() { circle(r = 20, $fn = 160); circle(r = 15, $fn = 160); }
        color(gold) linear_extrude(height = 0.35) difference() { circle(r = 15, $fn = 160); circle(r = 13.6, $fn = 160); }
        color([1, 0.95, 0.8]) translate([10.2, 10.2, 0]) cylinder(r = 1.8, h = 0.5);
    }
    color([0.01, 0.01, 0.015]) translate([0, rail_y, H - 0.4]) rbox(150, 26, 0.8, 13);
    color([0.25, 0.22, 0.18]) translate([-52, rail_y - 0.6, H + 0.42]) cube([104, 1.2, 0.2]);
    // つまみ：黒い月に金の縁（ダイヤモンドリング）
    translate([knob_x, rail_y, H + 0.45]) {
        color(ink) luna_knob_body();
        color(gold) translate([0, 0, 0.6]) scale([16.4, 19.4, 1]) cylinder(r = 1, h = 1, $fn = 96);
        color([1, 0.95, 0.8]) translate([11, 12, 5]) sphere(r = 1.6);
    }
    // キー：上面に金の細い輪
    for (sx = [-1, 1]) translate([sx * 52, 8, H + 0.05]) rotate([0, 0, -sx * 12])
        for (i = [-1 : 1]) translate([sx * i * 22, i == 0 ? 3 : 0, 0]) {
            keycap(8, [0.06, 0.06, 0.08]);
            color(sx == -1 && i == 0 ? gold : [0.55, 0.45, 0.28]) translate([0, 0, 8]) linear_extrude(height = 0.3) difference() { circle(r = 5.5); circle(r = sx == -1 && i == 0 ? 3.5 : 4.8); }
        }
    luna_keys(0, [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0.09, 0.09, 0.11]); // 親指バーだけ使う（キーは上で描いた）
    // パームレスト：黒地に同心円の波紋
    for (sx = [-1, 1]) translate([sx * 50, -50, H - 2.2]) {
        color([0.08, 0.08, 0.1]) scale([1, 0.62, 0.13]) sphere(r = 36, $fn = 96);
        for (r = [8 : 6 : 30]) color([0.3, 0.26, 0.18]) translate([0, 0, 4.55 - 4.7 * (r / 36) * (r / 36)]) scale([1, 0.62, 1]) linear_extrude(height = 0.3) difference() { circle(r = r + 0.5); circle(r = r); }
    }
    color(gold) translate([0, -71.6, H / 2 - 3]) rotate([90, 0, 0]) linear_extrude(height = 0.6)
        text("LUNAR TRAILS", size = 5.2, font = "Noto Sans CJK JP:style=Bold", halign = "center", spacing = 1.35);
}

// ---- D. 月面と地球の出：天板全体が月面（クレーター）、奥から青い地球が昇る。レーンは探査車のわだち ----
module surface() {
    H = 30; rail_y = 48; knob_x = 28; ground = [0.6, 0.6, 0.62];
    color([0.32, 0.33, 0.37]) lunatore_outline(H);
    // 天板：クレーターを散らした月面
    color(ground) translate([0, 0, H]) difference() {
        linear_extrude(height = 1) offset(r = -1.5) lunatore_2d();
        for (c = [[-80, 20, 6], [-62, -22, 4], [-30, -40, 3], [-12, 18, 5], [8, -6, 3], [20, -48, 6], [40, -20, 2.5], [78, -8, 5], [86, 28, 3], [-90, -5, 2.5], [0, -30, 4], [62, -40, 3], [-45, 2, 2], [30, 14, 2.4]])
            translate([c[0], c[1], 1 + c[2] * 0.75]) sphere(r = c[2], $fn = 40);
    }
    // 奥の左の縁から昇る地球（天板にはめ込む色違いのパーツ）
    module earth_part(h, c) color(c) translate([0, 0, H + 1]) linear_extrude(height = h) intersection() { offset(r = -2) lunatore_2d(); translate([-84, 58]) children(); }
    earth_part(0.3, [0.18, 0.42, 0.85]) circle(r = 15, $fn = 96);
    earth_part(0.4, [0.25, 0.6, 0.35]) translate([4, -3]) scale([1, 1.4]) circle(r = 4.5, $fn = 48);
    earth_part(0.45, [0.94, 0.96, 0.99]) for (a = [[-6, -6, 3.5], [-2, 4, 3], [8, 6, 2.5]]) translate([a[0], a[1]]) circle(r = a[2], $fn = 48);
    // レーン：わだち（2 本の溝と横の刻み）
    color([0.22, 0.22, 0.25]) translate([0, rail_y, H + 0.3]) rbox(150, 24, 0.9, 12);
    for (x = [-66 : 4 : 66]) color([0.4, 0.4, 0.43]) translate([x, rail_y - 11, H + 1.21]) cube([1.6, 3, 0.15]);
    for (x = [-66 : 4 : 66]) color([0.4, 0.4, 0.43]) translate([x, rail_y + 8, H + 1.21]) cube([1.6, 3, 0.15]);
    color([0.1, 0.1, 0.12]) translate([-52, rail_y - 0.6, H + 1.22]) cube([104, 1.2, 0.2]);
    // つまみ：白い探査機のような、角を落としたつまみ
    translate([knob_x, rail_y, H + 1.25]) {
        color([0.93, 0.93, 0.9]) render() intersection() { luna_knob_body(); translate([-40, -40, 4.5]) cube([80, 80, 20]); }
        color([0.85, 0.55, 0.2]) render() intersection() { luna_knob_body(); translate([-40, -40, 0]) cube([80, 80, 4.5]); }
        color([0.2, 0.3, 0.5]) translate([0, 10, 9]) rotate([-35, 0, 0]) cube([10, 5, 0.6], center = true);
    }
    luna_keys(H + 1, [0.85, 0.85, 0.83], [0.95, 0.95, 0.93], [0.85, 0.55, 0.2], [0.85, 0.55, 0.2]);
    for (sx = [-1, 1]) translate([sx * 50, -50, H - 1.6]) color([0.7, 0.7, 0.72]) scale([1, 0.62, 0.13]) sphere(r = 36, $fn = 96);
    color([0.92, 0.92, 0.9]) translate([0, -71.6, H / 2 - 3]) rotate([90, 0, 0]) linear_extrude(height = 0.6)
        text("LUNAR TRAILS", size = 5.2, font = "Noto Sans CJK JP:style=Bold", halign = "center", spacing = 1.35);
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

if (concept == "lunatore") lunatore();
else if (concept == "phase") phase();
else if (concept == "eclipse") eclipse();
else if (concept == "surface") surface();
else if (concept == "angled") angled();
else if (concept == "split") split();
else if (concept == "slim") slim();
else glow_concept();
