// Lunar Trails 専用コントローラーの筐体（OpenSCAD）
//
// 仮案：左右一体型・6 キー横一列。真ん中にレバー、6 キーの下にクリック用の 2 ボタン。
//
//   [S][D][F]  ( レバー )  [J][K][L]
//      [ClickL]              [ClickR]
//
// 出力するもの：part を変えて 1 つずつ STL に書き出す（README の「STL の書き出し」）。
//   "top"     天板（スイッチを差す板。レバーの溝つき）
//   "bottom"  底の箱（Pico の台、レバーのつまみ（ボリューム）の台、ネジの柱）
//   "lever"   レバーの腕（ボリュームの軸に差す）
//   "knob"    レバーの頭（腕の先に差して接着）
//   "assembly" 組み上がりの確認用（印刷しない）
part = "assembly";

/* [キー] */
key_pitch = 22;          // 6 キーの間隔（普通のキーボードは 19.05。音ゲー向けに少し広め）
lever_half = 38;         // 真ん中からいちばん内側のキーの中心まで（レバーのための空き）
click_type = "mx";       // 下の 2 ボタン："mx"（キーと同じスイッチ）、"arcade24"（24mm アケボタン）、"arcade30"（30mm）
click_y = -32;           // 下の 2 ボタンの位置（キーの列からの前後）
click_x = 60;            // 下の 2 ボタンの左右の位置（真ん中から）

/* [箱] */
margin_side = 10;        // いちばん外側のキーから箱の端まで
y_back = 28;             // キーの列から箱の奥の端まで
y_front = -62;           // キーの列から箱の手前の端まで（手を置く場所を含む）
tray_h = 30;             // 底の箱の高さ
top_t = 4;               // 天板の厚さ
plate_t = 1.5;           // スイッチのツメが掛かる部分の厚さ（MX は 1.5mm）
wall = 2.4;
floor_t = 2.4;
corner_r = 6;

/* [レバー] */
lever_depth = 24;        // 天板の上面から、レバーの回転軸（ボリュームの軸）までの深さ
lever_swing = 40;        // 片側に倒せる角度（度）
lever_above = 32;        // 天板から上に出る腕の長さ
arm_w = 8;               // 腕の幅（左右）
arm_t = 6;               // 腕の厚さ（前後）
slot_w = 10;             // 天板の溝の幅
shaft_d = 6.15;          // ボリュームの軸の太さ（D カット 6mm）
shaft_flat = 4.6;        // D カットの平らな面までの距離
bushing_d = 7.4;         // ボリュームのネジ部分（M7）を通す穴
bracket_y = 8;           // ボリュームを留める板の前の面の位置（腕はこれより手前、y=0 のあたりで動く）
knob_d = 24;

/* [Pico] */
pico_x = 60;             // Pico を置く左右の位置（右のキーの下）
standoff_h = 4;

$fn = 64;

W = 2 * (lever_half + key_pitch * 2 + key_pitch / 2 + margin_side);
D = y_back - y_front;
H = tray_h + top_t;
pivot_z = H - lever_depth;
slot_half = lever_depth * tan(lever_swing) + arm_w / 2 / cos(lever_swing) + 1;

assert(slot_half + 9 <= lever_half, "レバーの溝がキーの穴にぶつかります。lever_half を広げるか lever_swing を小さくしてください");

function key_xs() = [for (i = [0:2]) lever_half + key_pitch * i];
screw_inset = 6;
screw_pts = [for (sx = [-1, 1], sy = [0, 1])
    [sx * (W / 2 - screw_inset), sy == 0 ? y_front + screw_inset : y_back - screw_inset]];

module rounded_box(w, y0, y1, h, r) {
    hull() for (x = [-w / 2 + r, w / 2 - r], y = [y0 + r, y1 - r]) translate([x, y, 0]) cylinder(r = r, h = h);
}

// ---- 天板 ----

module switch_hole(type) {
    if (type == "mx") {
        // 上から 14mm 角の穴、下からはツメのために広げて薄くする
        translate([-7, -7, -1]) cube([14, 14, top_t + 2]);
        translate([-8, -8, -1]) cube([16, 16, top_t - plate_t + 1]);
    } else {
        d = type == "arcade24" ? 24 : 30;
        translate([0, 0, -1]) cylinder(d = d, h = top_t + 2);
        translate([0, 0, -1]) cylinder(d = d + 6, h = top_t - plate_t + 1);
    }
}

module top_plate() {
    difference() {
        rounded_box(W, y_front, y_back, top_t, corner_r);
        for (s = [-1, 1], x = key_xs()) translate([s * x, 0, 0]) switch_hole("mx");
        for (s = [-1, 1]) translate([s * click_x, click_y, 0]) switch_hole(click_type);
        // レバーの溝
        hull() for (s = [-1, 1]) translate([s * (slot_half - slot_w / 2), 0, -1]) cylinder(d = slot_w, h = top_t + 2);
        // ネジ（M3 皿ネジ）
        for (p = screw_pts) translate([p[0], p[1], -1]) {
            cylinder(d = 3.4, h = top_t + 2);
            translate([0, 0, top_t + 1 - 1.8]) cylinder(d1 = 3.4, d2 = 6.4, h = 1.8 + 0.01);
        }
    }
}

// ---- 底の箱 ----

module pico_standoffs() {
    // Pico の穴：11.4mm × 47mm。USB 側を奥の壁につける（基板の長さ 51mm）
    y_usb_edge = y_back - wall;
    for (dx = [-5.7, 5.7], dy = [2, 49]) translate([pico_x + dx, y_usb_edge - dy, floor_t - 0.01])
        difference() {
            cylinder(d = 5, h = standoff_h);
            cylinder(d = 1.9, h = standoff_h + 1); // M2 タッピングネジ
        }
}

module pot_bracket() {
    // ボリュームを留める板（XZ 面）。軸は前（-y）に向けて通す
    t = 3;
    difference() {
        union() {
            translate([-12, bracket_y, 0]) cube([24, t, pivot_z + 9]);
            // 倒れないように後ろへ支え
            for (sx = [-12, 12 - 2]) translate([sx, bracket_y, 0])
                hull() {
                    cube([2, t, pivot_z + 9]);
                    cube([2, 14, floor_t]);
                }
        }
        translate([0, bracket_y - 1, pivot_z]) rotate([-90, 0, 0]) cylinder(d = bushing_d, h = t + 2);
    }
}

module bottom_case() {
    difference() {
        rounded_box(W, y_front, y_back, tray_h, corner_r);
        translate([0, 0, floor_t]) rounded_box(W - 2 * wall, y_front + wall, y_back - wall, tray_h, corner_r - wall);
        // USB の穴（Pico の位置）
        translate([pico_x - 6, y_back - wall - 1, floor_t + standoff_h + 1.5 - 1]) cube([12, wall + 2, 8]);
    }
    // ネジの柱（M3 インサート用の穴 4.2mm）
    for (p = screw_pts) translate([p[0], p[1], 0])
        difference() {
            cylinder(d = 9, h = tray_h);
            translate([0, 0, tray_h - 6]) cylinder(d = 4.2, h = 7);
        }
    pico_standoffs();
    pot_bracket();
}

// ---- レバー ----

module lever_arm() {
    hub_d = 14;
    hub_l = 8;
    len = lever_depth + lever_above;
    // 寝かせて印刷できるよう、腕の厚さ方向を Z にして作る
    difference() {
        union() {
            cylinder(d = hub_d, h = arm_t);
            translate([-arm_w / 2, 0, 0]) cube([arm_w, len, arm_t]);
        }
        // D カットの軸穴
        translate([0, 0, -1]) intersection() {
            cylinder(d = shaft_d, h = arm_t + 2);
            translate([-shaft_d / 2, -shaft_d / 2, 0]) cube([shaft_d, shaft_flat, arm_t + 2]);
        }
    }
}

module lever_knob() {
    difference() {
        sphere(d = knob_d);
        // 腕の先を差す穴（少し緩め。接着する）
        translate([-(arm_w + 0.4) / 2, -(arm_t + 0.4) / 2, -knob_d]) cube([arm_w + 0.4, arm_t + 0.4, knob_d / 2 + 4]);
    }
}

// ---- 出力 ----

module assembly() {
    color("dimgray") bottom_case();
    color("silver", 0.6) translate([0, 0, tray_h]) top_plate();
    // 腕：軸（y 方向）まわりに回る。y = 0 付近が腕の厚さの真ん中
    color("orange") translate([0, arm_t / 2, pivot_z]) rotate([90, 0, 0]) lever_arm();
    color("orange") translate([0, 0, pivot_z + lever_depth + lever_above]) lever_knob();
    // キーの位置の目印
    for (s = [-1, 1], x = key_xs()) color("white") translate([s * x - 9, -9, H]) cube([18, 18, 8]);
    for (s = [-1, 1]) color("skyblue") translate([s * click_x - 9, click_y - 9, H]) cube([18, 18, 8]);
}

if (part == "top") top_plate();
else if (part == "bottom") bottom_case();
else if (part == "lever") lever_arm();
else if (part == "knob") lever_knob();
else assembly();

echo(str("外形 ", W, " x ", D, " x ", H, " mm、レバーの溝 ±", slot_half, " mm"));
