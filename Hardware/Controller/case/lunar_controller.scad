// Lunar Trails 専用コントローラーの筐体（OpenSCAD）
//
// 仮案：左右一体型・6 キー横一列。真ん中に月球トラックボール（または レバー）、6 キーの下にクリック用の 2 ボタン。
//
//   [S][D][F]  ( 月球 )  [J][K][L]
//      [ClickL]            [ClickR]
//
// 出力するもの：part を変えて 1 つずつ STL に書き出す（README の「STL の書き出し」）。
//   "top"     天板（スイッチを差す板。ボールの穴／レバーの溝つき）
//   "bottom"  底の箱（Pico の台、ボールの受け／ボリュームの台、ネジの柱）
//   "lever"   レバーの腕（center = "lever" のときだけ）
//   "knob"    レバーの頭（center = "lever" のときだけ）
//   "assembly" 組み上がりの確認用（印刷しない）
part = "assembly";

// 真ん中の操作部："trackball"（月球トラックボール）か "lever"（レバー）
center = "trackball";        // レバー版も残してある

/* [キー] */
key_pitch = 22;          // 6 キーの間隔（普通のキーボードは 19.05。音ゲー向けに少し広め）
lever_half = center == "trackball" ? 42 : 38; // 真ん中からいちばん内側のキーの中心まで（操作部のための空き）
click_type = "mx";       // 下の 2 ボタン："mx"（キーと同じスイッチ）、"arcade24"（24mm アケボタン）、"arcade30"（30mm）
click_y = -32;           // 下の 2 ボタンの位置（キーの列からの前後）
click_x = 60;            // 下の 2 ボタンの左右の位置（真ん中から）

/* [箱] */
margin_side = 10;        // いちばん外側のキーから箱の端まで
y_back = 28;             // キーの列から箱の奥の端まで
y_front = -62;           // キーの列から箱の手前の端まで（手を置く場所を含む）
tray_h = center == "trackball" ? 42 : 30; // 底の箱の高さ（ボールの下にセンサーが入るぶん、トラックボールは高い）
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

/* [トラックボール] */
ball_d = 57.2;           // ボールの直径（ビリヤードの球 57.2mm。月の模様を塗る）
ball_y = -6;             // ボールの中心の前後位置（キーの列から）
ball_above = 24;         // 天板から上に出る高さ
bearing_d = 3;           // ボールを受ける小さな球（窒化ケイ素・ジルコニアの 3mm）
bearing_angle = 50;      // 受けの球の位置（真下からの角度）
sensor_gap = 2.4;        // PMW3360 のレンズの基準面（基板の上面）からボールの表面まで
sensor_pcb_t = 1.6;
sensor_hole_dx = 24;     // センサー基板の取り付け穴の間隔（左右）。お使いの基板に合わせる
sensor_hole_dy = 0;      // 同じく前後（0 なら 2 本の柱で留める）

/* [Pico] */
pico_x = 60;             // Pico を置く左右の位置（右のキーの下）
standoff_h = 4;

$fn = 64;

W = 2 * (lever_half + key_pitch * 2 + key_pitch / 2 + margin_side);
D = y_back - y_front;
H = tray_h + top_t;
pivot_z = H - lever_depth;
ball_z = H + ball_above - ball_d / 2;        // ボールの中心の高さ
ball_bottom = ball_z - ball_d / 2;
sensor_pcb_top = ball_bottom - sensor_gap;
slot_half = lever_depth * tan(lever_swing) + arm_w / 2 / cos(lever_swing) + 1;

if (center == "lever")
    assert(slot_half + 9 <= lever_half, "レバーの溝がキーの穴にぶつかります。lever_half を広げるか lever_swing を小さくしてください");
if (center == "trackball") {
    assert((ball_d + 2) / 2 + 9 <= lever_half, "ボールの穴がキーの穴にぶつかります。lever_half を広げてください");
    assert(sensor_pcb_top - sensor_pcb_t >= floor_t + 5, "センサーの下の空きが足りません。tray_h を高くするか ball_above を小さくしてください");
}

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
        if (center == "lever") {
            // レバーの溝
            hull() for (s = [-1, 1]) translate([s * (slot_half - slot_w / 2), 0, -1]) cylinder(d = slot_w, h = top_t + 2);
        } else {
            // ボールの穴（上から持ち上げて外せる大きさ）
            translate([0, ball_y, -1]) cylinder(d = ball_d + 2, h = top_t + 2, $fn = 128);
        }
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
    if (center == "lever") pot_bracket();
    else {
        ball_cup();
        sensor_mount();
    }
}

// ボールを 3 つの小さな球で受ける柱（120° おき）
module ball_cup() {
    r = ball_d / 2 + bearing_d / 2;
    for (a = [90, 210, 330]) {
        seat = [r * sin(bearing_angle) * cos(a), ball_y + r * sin(bearing_angle) * sin(a), ball_z - r * cos(bearing_angle)];
        difference() {
            hull() {
                translate([seat[0], seat[1], 0]) cylinder(d = 9, h = 1);
                translate(seat) sphere(d = bearing_d + 4);
            }
            translate([0, ball_y, ball_z]) sphere(d = ball_d + 1, $fn = 128); // ボールに当たらない
            translate(seat) sphere(d = bearing_d + 0.1);                        // 受けの球を押し込む（接着）
        }
    }
}

// PMW3360 の基板を、レンズを上（ボール側）にして載せる柱
module sensor_mount() {
    post_top = sensor_pcb_top - sensor_pcb_t;
    pts = sensor_hole_dy == 0
        ? [[-sensor_hole_dx / 2, 0], [sensor_hole_dx / 2, 0]]
        : [for (sx = [-1, 1], sy = [-1, 1]) [sx * sensor_hole_dx / 2, sy * sensor_hole_dy / 2]];
    for (p = pts) translate([p[0], ball_y + p[1], floor_t - 0.01])
        difference() {
            cylinder(d = 6, h = post_top - floor_t);
            cylinder(d = 1.9, h = post_top); // M2 タッピングネジ
        }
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
    if (center == "lever") {
        // 腕：軸（y 方向）まわりに回る。y = 0 付近が腕の厚さの真ん中
        color("orange") translate([0, arm_t / 2, pivot_z]) rotate([90, 0, 0]) lever_arm();
        color("orange") translate([0, 0, pivot_z + lever_depth + lever_above]) lever_knob();
    } else {
        color("lightyellow") translate([0, ball_y, ball_z]) sphere(d = ball_d, $fn = 96);
        color("green") translate([-12, ball_y - 10, sensor_pcb_top - sensor_pcb_t]) cube([24, 20, sensor_pcb_t]);
    }
    // キーの位置の目印
    for (s = [-1, 1], x = key_xs()) color("white") translate([s * x - 9, -9, H]) cube([18, 18, 8]);
    for (s = [-1, 1]) color("skyblue") translate([s * click_x - 9, click_y - 9, H]) cube([18, 18, 8]);
}

if (part == "top") top_plate();
else if (part == "bottom") bottom_case();
else if (part == "lever") lever_arm();
else if (part == "knob") lever_knob();
else assembly();

echo(str("外形 ", W, " x ", D, " x ", H, " mm"));
