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
center = "trackball";        // "rail"（奥のレーンをマウス型のつまみが滑る）、"crescent"（三日月の軌道スライダー）、"lever"（レバー）も出せる

/* [キー] */
key_pitch = 22;          // 6 キーの間隔（普通のキーボードは 19.05。音ゲー向けに少し広め）
lever_half = center == "trackball" ? 42 : center == "rail" ? 24 : 38; // 真ん中からいちばん内側のキーの中心まで（操作部のための空き）
click_type = "mx";       // 下の 2 ボタン："mx"（キーと同じスイッチ）、"arcade24"（24mm アケボタン）、"arcade30"（30mm）
click_y = center == "rail" ? -27 : -32;           // 下の 2 ボタンの位置（キーの列からの前後）
click_x = center == "rail" ? 22 : 60;            // 下の 2 ボタンの左右の位置（真ん中から）

/* [箱] */
margin_side = 10;        // いちばん外側のキーから箱の端まで
y_back = center == "rail" ? 72 : 28;             // キーの列から箱の奥の端まで
y_front = center == "rail" ? -60 : -62;           // キーの列から箱の手前の端まで（手を置く場所を含む）
tray_h = center == "trackball" ? 42 : center == "crescent" ? 34 : 30; // 底の箱の高さ（ボールの下にセンサーが入るぶん、トラックボールは高い）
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

/* [三日月の軌道スライダー] */
orbit_r = 50;            // 回転軸から つまみ までの半径
orbit_pivot_y = 20;      // 回転軸（ボリューム、軸は上向き）の前後位置。軌道は手前にふくらむ
orbit_swing = 35;        // 片側に動かせる角度（度）
orbit_slot_w = 9;        // 軌道の溝の幅
orbit_puck_d = 26;       // つまみ（平たい円盤）の直径
orbit_arm_z = 24;        // 腕の下面の高さ

/* [奥のレーン（rail）] */
rail_y = 44;             // レーンの中心の前後位置（キーの列から奥へ）
rail_travel = 100;       // つまみが動く距離（100mm のスライドボリューム）
rail_w = 50;             // レーンの幅（前後）
rail_depth = 2;          // レーンを天板に彫る深さ
fader_slot_w = 4;        // スライドボリュームのつまみ軸を通す溝
fader_hole_spacing = 120; // スライドボリュームを留めるネジ穴の間隔。お使いの部品に合わせる
mouse_w = 36;            // マウス型のつまみの幅（左右）
mouse_l = 50;            // 同じく長さ（前後）
mouse_h = 18;            // 同じく高さ
mouse_button = true;     // つまみの上半分を押せるボタンにする（中にマイクロスイッチ。配線はつまみと一緒に動く）
mouse_split = 0.42;      // つまみの上下の分かれ目（高さに対する割合）
mouse_gap = 0.8;         // 分かれ目のすき間

// キーの手前のクリック 2 つ（親指で押す）。スライダー系は、つまみのクリックと両方つける
bottom_buttons = true;
// 親指ボタンのキャップ："crescent"（三日月形。左右で向かい合わせ）か "plain"（市販の 1u）
//   "thumb_arc"（親指の動く弧に沿った曲がったバー。左右対称）もある
click_cap = (center == "rail" || center == "crescent") ? "thumb_arc" : "plain";
// thumb_arc：手のひらの付け根あたりを中心に、親指の先が描く弧（左手側の値。右は左右反転）
thumb_pivot = [-30, -160]; // 弧の中心（キーの列が y = 0）。遠くに置いて、ゆるい弓なりにする
thumb_r = 130;             // 弧の半径
thumb_a0 = 82.9;           // 弧の内側の端の角度（x ≈ -14）
thumb_a1 = 97.1;           // 弧の外側の端の角度（x ≈ -46、D の下あたり）
thumb_w = 16;              // バーの幅

/* [Pico] */
pico_x = center == "rail" ? 75 : 60;             // Pico を置く左右の位置（右のキーの下）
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
if (center == "crescent")
    assert(!bottom_buttons || orbit_r * sin(orbit_swing) + orbit_puck_d / 2 + 2 <= click_x - 9, "つまみが下のボタンにぶつかります");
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
        if (bottom_buttons)
            for (s = [-1, 1]) translate([s * click_x, click_y, 0]) {
                if (click_cap == "thumb_arc") {
                    // 下の for の translate を打ち消して、弧のバーの形に穴を開ける（スイッチは下に隠す）
                    translate([-s * click_x, -click_y, -1]) mirror([s > 0 ? 1 : 0, 0, 0]) {
                        linear_extrude(height = top_t + 2) offset(r = 0.6) thumb_arc_2d();
                        for (a = thumb_switch_angles()) translate(thumb_point(a)) translate([-9, -9, 0]) cube([18, 18, top_t - 1.2 + 1]);
                        linear_extrude(height = top_t - 1.2 + 1) offset(r = 3) thumb_arc_2d();
                    }
                } else if (click_cap == "crescent") {
                    // 天板には三日月の穴だけを開け、スイッチは下に隠す（スイッチは天板の裏の小さな台に留める）
                    translate([0, 0, -1]) linear_extrude(height = top_t + 2) mirror([s > 0 ? 1 : 0, 0]) offset(r = 0.6) crescent_2d(12);
                    translate([-9, -9, -1]) cube([18, 18, top_t - 1.2 + 1]);
                } else switch_hole(click_type);
            }
        if (center == "rail") {
            rail_len = rail_travel + mouse_w + 12;
            // レーン（角の丸い長円）を彫る
            translate([0, rail_y, top_t - rail_depth])
                hull() for (sx = [-1, 1]) translate([sx * (rail_len - rail_w) / 2, 0, 0]) cylinder(d = rail_w, h = rail_depth + 1, $fn = 96);
            // スライドボリュームのつまみ軸の溝と、留めるネジ穴
            translate([-(rail_travel + fader_slot_w) / 2, rail_y - fader_slot_w / 2, -1]) cube([rail_travel + fader_slot_w, fader_slot_w, top_t + 2]);
            for (sx = [-1, 1]) translate([sx * fader_hole_spacing / 2, rail_y, -1]) cylinder(d = 3.2, h = top_t + 2);
        } else if (center == "crescent") {
            // 軌道の溝（回転軸を中心にした円弧）
            translate([0, orbit_pivot_y, -1]) orbit_arc(orbit_r, orbit_slot_w, top_t + 2);
            // 三日月の形に 1mm 彫る（溝が三日月の内側の弧になる）
            translate([0, orbit_pivot_y, top_t - 1]) crescent_shape(1.01);
        } else if (center == "lever") {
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
    else if (center == "crescent") orbit_shelf();
    else if (center == "trackball") {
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

// マウス型のつまみ。下の溝にスライドボリュームのつまみ軸を差し込む。
// mouse_button のときは上半分が押せるカバーになり、手前（-y）側のうすい板でしなって、中のマイクロスイッチを押す
module mouse_body() {
    intersection() {
        scale([mouse_w / 2, mouse_l / 2, mouse_h]) sphere(r = 1, $fn = 120);
        translate([-mouse_w, -mouse_l, 0]) cube([2 * mouse_w, 2 * mouse_l, mouse_h + 1]);
    }
}

module rail_mouse_base() {
    split = mouse_h * mouse_split;
    difference() {
        intersection() { mouse_body(); translate([-mouse_w, -mouse_l, 0]) cube([2 * mouse_w, 2 * mouse_l, mouse_button ? split : mouse_h + 1]); }
        translate([-1, -3, -1]) cube([2, 6, 11]);                    // スライドボリュームの軸
        if (mouse_button) translate([-6.5, 2, split - 6]) cube([13, 6.5, 7]); // マイクロスイッチ（D2F 相当）の台
        if (!mouse_button) translate([-0.75, mouse_l * 0.18, mouse_h * 0.6]) cube([1.5, mouse_l, mouse_h]); // 目印
    }
}

module rail_mouse_shell() {
    split = mouse_h * mouse_split + mouse_gap;
    difference() {
        intersection() { mouse_body(); translate([-mouse_w, -mouse_l, split]) cube([2 * mouse_w, 2 * mouse_l, mouse_h]); }
        // 中を空ける（厚さ 1.6mm）
        translate([0, 0, 0.01]) scale([(mouse_w / 2 - 1.6) / (mouse_w / 2), (mouse_l / 2 - 1.6) / (mouse_l / 2), (mouse_h - 1.6) / mouse_h]) mouse_body();
        // 位置の目印の線
        translate([-0.6, mouse_l * 0.12, mouse_h * 0.75]) cube([1.2, mouse_l, mouse_h]);
    }
}

module rail_mouse() {
    rail_mouse_base();
    if (mouse_button) rail_mouse_shell();
}

// 親指の弧のバー。2 つのスイッチ（並列につなぐ）で支え、どこを押しても沈むようにする
function thumb_point(a) = thumb_pivot + thumb_r * [cos(a), sin(a)];
function thumb_switch_angles() = [thumb_a0 + (thumb_a1 - thumb_a0) * 0.25, thumb_a0 + (thumb_a1 - thumb_a0) * 0.75];

module thumb_arc_2d() {
    step = 2;
    for (a = [thumb_a0 : step : thumb_a1 - step]) hull()
        for (b = [a, a + step]) translate(thumb_point(b)) circle(d = thumb_w, $fn = 48);
}

module thumb_arc_cap() {
    h = 7;
    difference() {
        union() {
            linear_extrude(height = h - 2) thumb_arc_2d();
            // 上の角を落として、親指が滑らかに乗るようにする
            for (i = [0 : 7]) translate([0, 0, h - 2 + i * 0.25]) linear_extrude(height = 0.25) offset(r = -0.2 * (i + 1)) thumb_arc_2d();
        }
        for (a = thumb_switch_angles()) translate(concat(thumb_point(a), [-0.01])) cross_stem(4);
    }
}

// 三日月形の親指ボタンのキャップ（MX の軸に差す）。角は +x（内側）を向く。印刷は上面を下にして
module crescent_cap() {
    h = 6;
    difference() {
        union() {
            linear_extrude(height = h - 1.2) crescent_2d(12);
            translate([0, 0, h - 1.2]) linear_extrude(height = 1.2, scale = 0.94) crescent_2d(12);
        }
        translate([0, 0, -0.01]) cross_stem(4);
    }
}

module cross_stem(h) {
    translate([-2.1, -0.65, 0]) cube([4.2, 1.3, h]);
    translate([-0.65, -2.1, 0]) cube([1.3, 4.2, h]);
}

module crescent_2d(r) {
    // 軸（原点）が三日月の太いところの真ん中に来るよう、右にずらす
    translate([r * 0.6, 0]) difference() {
        circle(r = r, $fn = 96);
        translate([r * 0.62, 0]) circle(r = r * 0.82, $fn = 96);
    }
}

// ---- 出力 ----

// 回転軸 (0,0) を中心にした円弧の溝（手前側、±orbit_swing）
module orbit_arc(r, w, h) {
    step = 2.5;
    for (a = [-orbit_swing : step : orbit_swing - step]) hull()
        for (b = [a, a + step]) rotate([0, 0, -90 + b]) translate([r, 0, 0]) cylinder(d = w, h = h);
}

// 三日月：手前の円から、奥の大きな円を引く。2 つの円が、軌道の両端の少し外（角）で交わるようにする
module crescent_shape(h) {
    tip_a = orbit_swing + 10;
    tip = (orbit_r + 2) * [sin(tip_a), -cos(tip_a)];
    function center_through(b) = (tip[0] * tip[0] + tip[1] * tip[1] - b * b) / (2 * (b + tip[1]));
    b_in = orbit_r - orbit_slot_w / 2 - 2;   // 内側の弧のいちばん手前（回転軸から）
    b_out = orbit_r + orbit_slot_w / 2 + 8;  // 外側の弧のいちばん手前
    c_in = center_through(b_in);
    c_out = center_through(b_out);
    difference() {
        translate([0, c_out, 0]) cylinder(r = c_out + b_out, h = h, $fn = 160);
        translate([0, c_in, -1]) cylinder(r = c_in + b_in, h = h + 2, $fn = 240);
    }
}

// ボリュームを上向きに留める棚
module orbit_shelf() {
    t = 3;
    shelf_bottom = orbit_arm_z - 14; // 軸の長さ 20mm のボリュームで、腕の穴に 6mm 入る
    difference() {
        union() {
            translate([-12, orbit_pivot_y - 12, shelf_bottom]) cube([24, 24, t]);
            for (sx = [-12, 9]) translate([sx, orbit_pivot_y - 12, 0]) cube([3, 24, shelf_bottom + t]);
        }
        translate([0, orbit_pivot_y, shelf_bottom - 1]) cylinder(d = bushing_d, h = t + 2);
    }
}

// 腕（ボリュームの軸から つまみ の柱まで）。印刷は平らなまま
module orbit_arm() {
    t = 6;
    difference() {
        union() {
            cylinder(d = 14, h = t);
            translate([0, -4, 0]) cube([orbit_r, 8, t]);
            // つまみの柱：天板を抜けて 1mm 上まで
            translate([orbit_r, 0, 0]) cylinder(d = orbit_slot_w - 1.5, h = H - orbit_arm_z + 1);
        }
        translate([0, 0, -1]) intersection() {
            cylinder(d = shaft_d, h = t + 2);
            translate([-shaft_d / 2, -shaft_d / 2, 0]) cube([shaft_d, shaft_flat, t + 2]);
        }
        translate([orbit_r, 0, H - orbit_arm_z - 8]) cylinder(d = 2.5, h = 10); // つまみを留める M3 タッピング
    }
}

// 三日月の軌道のつまみ：台座の上に、押せる満月のドーム（中にマイクロスイッチ）
module orbit_puck_base() {
    difference() {
        cylinder(d = orbit_puck_d, h = 5);
        translate([0, 0, -1]) cylinder(d = 3.2, h = 20);
    }
}

module orbit_puck_dome() {
    translate([0, 0, 5 + mouse_gap]) difference() {
        scale([1, 1, 0.42]) sphere(d = orbit_puck_d - 2, $fn = 96);
        translate([-orbit_puck_d, -orbit_puck_d, -orbit_puck_d]) cube([2 * orbit_puck_d, 2 * orbit_puck_d, orbit_puck_d]);
    }
}

module orbit_puck() { orbit_puck_base(); orbit_puck_dome(); }

module assembly() {
    color("dimgray") bottom_case();
    color("silver", 0.6) translate([0, 0, tray_h]) top_plate();
    if (center == "rail") {
        translate([22, rail_y, H - rail_depth + 0.5]) {
            color([0.25, 0.27, 0.35]) rail_mouse_base();
            if (mouse_button) color([0.93, 0.91, 0.82]) rail_mouse_shell();
        }
    } else if (center == "crescent") {
        a = 20; // 少し右に動かした状態
        color("orange") translate([0, orbit_pivot_y, orbit_arm_z]) rotate([0, 0, -90 + a]) orbit_arm();
        translate([0, orbit_pivot_y, 0]) rotate([0, 0, -90 + a]) translate([orbit_r, 0, H + 0.5]) {
            color([0.25, 0.27, 0.35]) orbit_puck_base();
            color([0.93, 0.91, 0.82]) orbit_puck_dome();
        }
    } else if (center == "lever") {
        // 腕：軸（y 方向）まわりに回る。y = 0 付近が腕の厚さの真ん中
        color("orange") translate([0, arm_t / 2, pivot_z]) rotate([90, 0, 0]) lever_arm();
        color("orange") translate([0, 0, pivot_z + lever_depth + lever_above]) lever_knob();
    } else {
        color("lightyellow") translate([0, ball_y, ball_z]) sphere(d = ball_d, $fn = 96);
        color("green") translate([-12, ball_y - 10, sensor_pcb_top - sensor_pcb_t]) cube([24, 20, sensor_pcb_t]);
    }
    // キーの位置の目印
    for (s = [-1, 1], x = key_xs()) color("white") translate([s * x - 9, -9, H]) cube([18, 18, 8]);
    if (bottom_buttons) for (s = [-1, 1]) {
        if (click_cap == "thumb_arc") color([0.93, 0.91, 0.82]) translate([0, 0, H - 1.5]) mirror([s > 0 ? 1 : 0, 0, 0]) thumb_arc_cap();
        else if (click_cap == "crescent") color([0.93, 0.91, 0.82]) translate([s * click_x, click_y, H - 1.5]) mirror([s > 0 ? 1 : 0, 0, 0]) crescent_cap();
        else color("skyblue") translate([s * click_x - 9, click_y - 9, H]) cube([18, 18, 8]);
    }
}

if (part == "top") top_plate();
else if (part == "bottom") bottom_case();
else if (part == "lever") lever_arm();
else if (part == "knob") lever_knob();
else if (part == "orbit_arm") orbit_arm();
else if (part == "puck") orbit_puck();
else if (part == "mouse") rail_mouse();
else if (part == "click_cap") crescent_cap();
else assembly();

echo(str("外形 ", W, " x ", D, " x ", H, " mm"));
