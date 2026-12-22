// Lunar Trails 専用コントローラー A 案の筐体（OpenSCAD、印刷用）
//
//   6 キーは 30mm のアケボタン（三和 OBSF-30 など）。左右 3 つずつ、手首の角度に合わせて 12° のハの字。
//   奥のレーンをマウス型のつまみが滑る（100mm スライドボリューム）。つまみの上を押すとクリック。
//   ボタンの手前に親指で押す弓なりのバー 2 本（MX スイッチ 2 個ずつ）。手前に手のひらを置く台。
//
//            ═════════(つまみ)═════════
//     (S)  (D)  (F)              (J)  (K)  (L)
//          ( バー )              ( バー )
//       ( 手のひら )            ( 手のひら )
//
// 本体は約 286 × 176 × 42mm。Zortrax M200 Plus（200×200mm）に載るよう、天板と底の箱を左右に分けて刷り、
// 真ん中でつなぎの板とネジでつなぐ。part を変えて 1 つずつ STL に書き出す（README の「STL の書き出し」）。
//   "top_l" / "top_r"         天板の左・右（上面をベッドに向けて刷る）
//   "bottom_l" / "bottom_r"   底の箱の左・右
//   "joiner"                  左右をつなぐ板（4 枚刷る）
//   "knob_base"               つまみの下半分（スライドボリュームのレバーに差す。中にマイクロスイッチ）
//   "knob_shell"              つまみの上半分（押すとクリック。後ろを軸にして前が沈む）
//   "thumb_bar"               親指のバー（2 本刷る。左右共通）
//   "top_one" / "bottom_one"  外注の大きいプリンター向けに、天板・底の箱を分けずに 1 個で（つなぎの板は要らない）
//   "thumb_bar_x2"            親指のバー 2 本を並べて一度に刷る
//   "palm"                    手のひらの台（2 個刷る。色を変えて刷り、天板に貼る）
//   "assembly"                組み上がりの確認用（印刷しない）
part = "assembly";

/* [全体] */
W = 286;                 // 横幅
D_back = 72;             // ボタンの列から奥の端まで
D_front = -104;          // ボタンの列から手前の端まで
H = 42;                  // 高さ（天板の上面まで）。アケボタンは板の下に 33mm ほど要る
top_t = 4;               // 天板の厚さ
plate_t = 1.5;           // MX スイッチのツメが掛かる部分の厚さ
wall = 2.4;
floor_t = 2.4;
lip_h = 10;              // 天板のまわりの壁（下に垂らす高さ）。反りにくく、たわみにくくする
rib_h = 5;               // 天板の裏の格子のリブの高さ
rib_t = 1.6;
rib_pitch = 28;
limb_r = 900;            // 奥の縁の弧（月の輪郭）の半径

/* [ボタン] */
button_hole = 30;        // ボタンの取り付け穴（OBSF-30 は 30mm）
button_panel = 3;        // ボタンのまわりの板の厚さ（OBSF-30 は 2〜3.9mm）
button_bezel = 33;       // ボタンの縁の直径（見た目と間隔の確認用）
button_below = 33;       // 板の下に出る深さ（マイクロスイッチと端子を含む）
tilt = 12;               // ハの字の角度
group_x = 78;            // 左右のボタンのまとまりの中心（真ん中から）
group_y = 0;
key_pitch = 37;          // ボタンの間隔
mid_up = 5;              // 中指のボタン（D・K）を奥へずらす量

/* [親指のバー] */
thumb_off = [-30, -46];  // まとまりの中心からのバーの位置（左手側。右は左右反転）
thumb_rot = 6;
thumb_r = 120;           // バーの弓なりの半径
thumb_span = 8;          // バーの長さ（弧の片側の角度）
thumb_w = 15;
thumb_sw = 5;            // バーの下の 2 個のスイッチの位置（弧の角度）
bar_t = 4.5;
stem_cross_l = 4.5;      // MX 軸の十字の受け（長さ）。実物 4.0mm。刺さらなければ大きく、ゆるければ小さく
stem_cross_w = 1.55;     // 同（幅）。実物 1.3mm
stem_boss_d = 5.9;

/* [手のひらの台] */
palm_x = 76;
palm_y = -80;
palm_r = 32;             // 台の半径（左右）。前後はこの 0.62 倍
palm_h = 6;              // 天板から出る高さ
palm_pocket = 0;

/* [レーンとスライドボリューム] */
rail_y = 50;
rail_len = 150;
rail_w = 28;
rail_depth = 1.5;
travel = 100;
// ↓ スライドボリュームの寸法。初期値は Bourns PTB0143-2010BPB103（100mm、B10K、レバー 10mm）。ほかの部品なら合わせる
fader_len = 128;
fader_body_w = 16;
fader_lever_w = 4;
fader_lever_t = 1.2;
fader_lever_h = 10;      // 取り付け面からレバーの先まで
fader_hole_spacing = 120;
fader_screw_d = 3.2;

/* [つまみ] */
knob_w = 32;
knob_l = 40;
knob_h = 16;
knob_split = 5;
knob_gap = 0.6;
knob_float = 0.6;
lever_in = 6;
shell_t = 1.6;
msw = [12.8, 5.8, 6.5];  // マイクロスイッチ（オムロン D2F-01）の長さ・幅・高さ
msw_y = 8;
pin_d = 1.9;             // 上半分の軸。1.75mm のフィラメントを差して軸にする

/* [Pico] */
pico_c = [113.5, 45];    // Pico の中心（右の奥）。横向きに置いて USB を右の壁に向ける
standoff_h = 4;

/* [ネジ] */
// 天板と底の箱を留めるネジ（左右対称に置く。x は右側の値）
screw_half = [[132, 15], [130, -40], [95, -92], [30, -95], [20, 28]];
screw_pts = [for (p = screw_half, sx = [-1, 1]) [sx * p[0], p[1]]];
// 左右をつなぐ板のネジ（真ん中から ±joiner_dx）
joiner_dx = 15;
joiner_top_y = [-20, -70];   // 天板の裏のつなぎ
joiner_bot_y = [0, -60];     // 底の箱の床のつなぎ
joiner_len = 50;
joiner_w = 12;
joiner_t = 4;
boss_len = 6;
insert_d = 4.2;          // M3 熱圧入インサートの穴
insert_l = 5.5;

$fn = 48;

// ---- 外形 ----

module outline_2d() {
    intersection() {
        hull() {
            translate([0, (D_back - 10) / 2]) offset(r = 16) square([W - 32, D_back + 10 - 32], center = true);
            translate([0, (D_front - 50) / 2]) offset(r = 24) square([W - 40 - 48, -50 - D_front - 48], center = true);
        }
        translate([0, D_back - limb_r]) circle(r = limb_r, $fn = 720);
    }
}
module half_2d(sx) intersection() { outline_2d(); translate([sx > 0 ? 0 : -W, -500]) square([W, 1000]); }

module at_group(sx) translate([sx * group_x, group_y]) rotate([0, 0, -sx * tilt]) children();
module at_key(sx, i) at_group(sx) translate([sx * i * key_pitch, i == 0 ? mid_up : 0]) children();
module at_bar(sx) at_group(sx) translate([sx * thumb_off[0], thumb_off[1]]) rotate([0, 0, sx * thumb_rot]) children();
function arc_pt(b) = [-thumb_r * sin(b), -thumb_r * (1 - cos(b))];
module at_bar_switch(sx, s) at_bar(sx) translate(arc_pt(s * thumb_sw)) rotate([0, 0, s * thumb_sw]) children();

module bar_2d() for (a = [-thumb_span : 1 : thumb_span - 1]) hull() for (b = [a, a + 1]) translate(arc_pt(b)) circle(d = thumb_w);
module palm_2d() scale([1, 0.62]) circle(r = palm_r, $fn = 96);

fader_face_z = H - rail_depth + knob_float + lever_in - fader_lever_h;
spacer_h = (H - top_t) - fader_face_z;

assert(spacer_h >= 0, "スライドボリュームのレバーが短すぎます（fader_lever_h を見直す）");
assert(H - top_t - floor_t >= button_below, "ボタンが底にぶつかります。H を高くしてください");
assert(key_pitch >= button_bezel + 2, "ボタンの縁どうしがぶつかります");

// ---- 天板（全体。左右に切って刷る） ----

module mx_hole() {
    translate([-7, -7, -1]) cube([14, 14, top_t + 2]);
    translate([-8, -8, -1]) cube([16, 16, top_t - plate_t + 1]);
}
module button_hole() {
    translate([0, 0, -1]) cylinder(d = button_hole, h = top_t + 2, $fn = 96);
    translate([0, 0, -1]) cylinder(d = button_hole + 10, h = top_t - button_panel + 1, $fn = 96); // ツメが掛かるよう下から薄くする
}

// 天板の裏でリブを避ける場所（ボタン、MX スイッチ、スライドボリューム）
module rib_keepout_2d() {
    for (sx = [-1, 1]) {
        for (i = [-1 : 1]) at_key(sx, i) circle(d = button_hole + 14, $fn = 64);
        for (s = [-1, 1]) at_bar_switch(sx, s) square(22, center = true);
    }
    translate([0, rail_y]) square([fader_len + 24, fader_body_w + 14], center = true);
}
module ribs_2d() difference() {
    intersection() {
        offset(r = -wall / 2) outline_2d();
        union() {
            for (x = [-W / 2 : rib_pitch : W / 2]) translate([x - rib_t / 2, -200]) square([rib_t, 400]);
            for (y = [-200 : rib_pitch : 200]) translate([-W, y - rib_t / 2]) square([2 * W, rib_t]);
        }
    }
    rib_keepout_2d();
}

module top_whole() {
    difference() {
        union() {
            linear_extrude(height = top_t) outline_2d();
            // まわりの壁
            translate([0, 0, -lip_h]) linear_extrude(height = lip_h + 0.01) difference() { outline_2d(); offset(r = -wall) outline_2d(); }
            // 裏の格子のリブ
            translate([0, 0, -rib_h]) linear_extrude(height = rib_h + 0.01) ribs_2d();
            for (p = screw_pts) translate([p[0], p[1], -boss_len]) cylinder(d = insert_d + 3.6, h = boss_len + 0.01);
            for (y = joiner_top_y, sx = [-1, 1]) translate([sx * joiner_dx, y, -boss_len]) cylinder(d = insert_d + 3.6, h = boss_len + 0.01);
            for (sx = [-1, 1]) translate([sx * fader_hole_spacing / 2, rail_y, -spacer_h]) cylinder(d = 8, h = spacer_h + 0.01);
        }
        for (p = screw_pts) translate([p[0], p[1], -boss_len - 0.01]) cylinder(d = insert_d, h = insert_l);
        for (y = joiner_top_y, sx = [-1, 1]) translate([sx * joiner_dx, y, -boss_len - 0.01]) cylinder(d = insert_d, h = insert_l);
        for (sx = [-1, 1]) {
            for (i = [-1 : 1]) at_key(sx, i) button_hole();
            for (s = [-1, 1]) at_bar_switch(sx, s) mx_hole();
            if (palm_pocket > 0) translate([sx * palm_x, palm_y, top_t - palm_pocket]) linear_extrude(height = 2) offset(r = 0.2) palm_2d();
        }
        // レーンのくぼみ
        translate([0, rail_y, top_t - rail_depth]) linear_extrude(height = 2) offset(r = rail_w / 2) square([rail_len - rail_w, 0.01], center = true);
        // レバーとつまみの線を通す溝
        translate([0, rail_y, -10]) linear_extrude(height = 20) offset(r = 2.5) square([travel + fader_lever_w, 0.01], center = true);
        // スライドボリュームのネジ（皿ネジ。上から留める）
        for (sx = [-1, 1]) translate([sx * fader_hole_spacing / 2, rail_y, 0]) {
            translate([0, 0, -30]) cylinder(d = fader_screw_d, h = 40);
            translate([0, 0, top_t - rail_depth - 1.8]) cylinder(d1 = fader_screw_d, d2 = 6.4, h = 1.81);
        }
    }
}
module top_half(sx) intersection() { top_whole(); translate([sx > 0 ? 0 : -W, -500, -50]) cube([W, 1000, 100]); }

// ---- 底の箱（全体。左右に切って刷る） ----

module bottom_whole() {
    inner_h = H - top_t;
    post_h = inner_h - boss_len - 0.3;
    difference() {
        union() {
            difference() {
                linear_extrude(height = inner_h - lip_h) outline_2d();
                translate([0, 0, floor_t]) linear_extrude(height = inner_h) offset(r = -wall) outline_2d();
            }
            for (p = screw_pts) translate([p[0], p[1], 0]) cylinder(d = 10, h = post_h); // 頭の穴 6.4mm のまわりに 1.8mm 残す
            for (y = joiner_bot_y, sx = [-1, 1]) translate([sx * joiner_dx, y, 0]) cylinder(d = insert_d + 3.6, h = floor_t + 6);
            for (dx = [-23.5, 23.5], dy = [-5.7, 5.7]) translate([pico_c[0] + dx, pico_c[1] + dy, 0]) cylinder(d = 5, h = floor_t + standoff_h);
        }
        // 下から M3 ネジ。頭は柱の中に沈める
        for (p = screw_pts) translate([p[0], p[1], -1]) {
            cylinder(d = 3.4, h = H);
            cylinder(d = 6.4, h = post_h - 5 + 1);
        }
        for (y = joiner_bot_y, sx = [-1, 1]) translate([sx * joiner_dx, y, floor_t + 6 - insert_l + 0.01]) cylinder(d = insert_d, h = insert_l);
        for (dx = [-23.5, 23.5], dy = [-5.7, 5.7]) translate([pico_c[0] + dx, pico_c[1] + dy, 2]) cylinder(d = 1.8, h = 10);
        // USB の穴（右の壁）
        translate([W / 2, pico_c[1], floor_t + standoff_h + 2.5]) cube([20, 13, 9], center = true);
        // 手前の面のロゴ
        translate([0, D_front + 0.6, inner_h / 2 - 3]) rotate([90, 0, 0]) linear_extrude(height = 2)
            text("LUNAR TRAILS", size = 7, font = "Noto Sans CJK JP:style=Bold", halign = "center", spacing = 1.35);
    }
}
module bottom_half(sx) intersection() { bottom_whole(); translate([sx > 0 ? 0 : -W, -500, -1]) cube([W, 1000, 100]); }

// 左右をつなぐ板（M3 ネジ 4 本でインサートに留める）
module joiner() difference() {
    hull() for (x = [-joiner_len / 2 + joiner_w / 2, joiner_len / 2 - joiner_w / 2]) translate([x, 0, 0]) cylinder(d = joiner_w, h = joiner_t);
    for (x = [-joiner_dx, joiner_dx]) translate([x, 0, -1]) cylinder(d = 3.4, h = joiner_t + 2);
}

// ---- つまみ ----

module knob_body() intersection() {
    scale([knob_w / 2, knob_l / 2, knob_h]) sphere(r = 1, $fn = 96);
    translate([-50, -50, 0]) cube([100, 100, knob_h + 1]);
}
module knob_inner() intersection() {
    scale([knob_w / 2 - shell_t, knob_l / 2 - shell_t, knob_h - shell_t]) sphere(r = 1, $fn = 96);
    translate([-50, -50, 0]) cube([100, 100, knob_h]);
}
hinge_y = -8;               // 上半分の軸の位置（後ろ寄り。ドームの低い縁を避けて内側に置く）
hinge_z = knob_split + 1;
post_x = 7.5;               // 軸を受ける柱（土台側）の左右の位置
ear_x = 4.5;                // 軸の耳（上半分側）の左右の位置

module knob_base() {
    difference() {
        union() {
            difference() {
                intersection() { knob_body(); translate([-50, -50, 0]) cube([100, 100, knob_split]); }
                // 中を空ける（床 2mm）
                translate([0, 0, 2]) intersection() { knob_inner(); translate([-50, -50, 0]) cube([100, 100, knob_split]); }
            }
            // 軸を受ける柱（左右）
            for (sx = [-1, 1]) translate([sx * post_x, hinge_y, 0]) hull() {
                translate([-1.5, -2.5, 0]) cube([3, 5, 0.1]);
                translate([0, 0, hinge_z]) rotate([0, 90, 0]) cylinder(d = 5, h = 3, center = true);
            }
            // レバーを差す台
            linear_extrude(height = lever_in + 1.2) square([fader_lever_w + 3, fader_lever_t + 3], center = true);
            // マイクロスイッチの受け（スイッチを上から入れて接着）
            translate([0, msw_y, 0]) difference() {
                translate([-msw[0] / 2 - 1.5, -msw[1] / 2 - 1.5, 0]) cube([msw[0] + 3, msw[1] + 3, 5]);
                translate([-msw[0] / 2 - 0.1, -msw[1] / 2 - 0.1, 2]) cube([msw[0] + 0.2, msw[1] + 0.2, 4]);
            }
        }
        // レバーを差す穴
        translate([0, 0, -0.01]) linear_extrude(height = lever_in) square([fader_lever_w + 0.3, fader_lever_t + 0.3], center = true);
        // スイッチの線を通す穴（スイッチの足の下）
        translate([0, msw_y, -1]) linear_extrude(height = 4) square([msw[0] - 3, 2.5], center = true);
        // 軸の穴（柱だけ。フィラメントを差して両側を接着する）
        translate([0, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(d = pin_d, h = 2 * post_x + 4, center = true);
    }
}

module knob_shell() {
    difference() {
        union() {
            difference() {
                intersection() { knob_body(); translate([-50, -50, knob_split + knob_gap]) cube([100, 100, knob_h]); }
                intersection() { knob_inner(); translate([-50, -50, 0]) cube([100, 100, knob_h]); }
            }
            // 軸の耳（柱の内側に入る）
            for (sx = [-1, 1]) intersection() {
                translate([sx * ear_x, hinge_y, hinge_z]) hull() {
                    rotate([0, 90, 0]) cylinder(d = 5, h = 2.6, center = true);
                    translate([-1.3, -2.5, 3]) cube([2.6, 5, 8]);
                }
                knob_body();
            }
            // スイッチのレバーを押す突起
            sw_top = 2 + msw[2] + 0.8;
            intersection() {
                translate([0, msw_y + 2, sw_top + 0.2]) cylinder(d = 4, h = knob_h);
                knob_body();
            }
        }
        // 耳の穴は下に開いた C 形にして、軸にパチンとはめる
        translate([0, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(d = pin_d + 0.2, h = 2 * ear_x + 4, center = true);
        translate([-ear_x - 2, hinge_y - 0.7, hinge_z - 4]) cube([2 * ear_x + 4, 1.4, 4]);
    }
}

// ---- 親指のバーと手のひらの台 ----

module thumb_bar() {
    difference() {
        union() {
            linear_extrude(height = bar_t) bar_2d();
            // MX スイッチの軸に差す十字の受け
            for (s = [-1, 1]) translate(arc_pt(s * thumb_sw)) translate([0, 0, -3.8]) cylinder(d = stem_boss_d, h = 3.81);
        }
        for (s = [-1, 1]) translate(arc_pt(s * thumb_sw)) rotate([0, 0, s * thumb_sw]) translate([0, 0, -3.81]) {
            translate([-stem_cross_l / 2, -stem_cross_w / 2, 0]) cube([stem_cross_l, stem_cross_w, 4]);
            translate([-stem_cross_w / 2, -stem_cross_l / 2, 0]) cube([stem_cross_w, stem_cross_l, 4]);
            // 入口を少し広げて差し込みやすくする
            for (r = [0, 90]) rotate([0, 0, r]) hull() {
                translate([-stem_cross_l / 2 - 0.4, -stem_cross_w / 2 - 0.4, -0.01]) cube([stem_cross_l + 0.8, stem_cross_w + 0.8, 0.01]);
                translate([-stem_cross_l / 2, -stem_cross_w / 2, 0.5]) cube([stem_cross_l, stem_cross_w, 0.01]);
            }
        }
    }
}

module palm() difference() {
    intersection() {
        translate([0, 0, palm_pocket - 0.2]) scale([1, 0.62, (palm_h + palm_pocket) / palm_r]) sphere(r = palm_r, $fn = 96);
        translate([-50, -50, 0]) cube([100, 100, 20]);
    }
    for (c = [[8, 6, 3.4], [-12, -4, 3.6], [18, -9, 2.6], [-2, -12, 3]])
        translate([c[0], c[1], palm_h + palm_pocket - 0.8 + c[2] * 0.85]) sphere(r = c[2], $fn = 40);
    translate([-50, -50, -1]) cube([100, 100, 1]);
}

// ---- 組み上がり ----

module assembly() {
    for (sx = [-1, 1]) translate([sx * 0.3, 0, 0]) {
        color([0.12, 0.13, 0.19]) bottom_half(sx);
        color([0.07, 0.08, 0.13]) translate([0, 0, H - top_t]) top_half(sx);
    }
    for (sx = [-1, 1]) {
        color([0.52, 0.53, 0.58]) translate([sx * palm_x, palm_y, H - palm_pocket]) palm();
        color([0.95, 0.94, 0.9]) at_bar(sx) translate([0, 0, H + 7]) thumb_bar();
        for (i = [-1 : 1]) at_key(sx, i) translate([0, 0, H]) {
            color([0.16, 0.18, 0.26]) cylinder(d = button_bezel, h = 3, $fn = 96);
            color(sx == 1 && i == -1 ? [0.45, 0.88, 1.0] : [0.55, 0.62, 0.78]) cylinder(d = 24, h = 8, $fn = 96);
        }
    }
    translate([20, rail_y, H - rail_depth + knob_float]) {
        color([0.12, 0.13, 0.19]) knob_base();
        color([0.95, 0.94, 0.9]) knob_shell();
    }
}

if (part == "top_one") translate([0, 0, top_t]) rotate([180, 0, 0]) top_whole(); // 外注（大きいプリンター）向け：天板を 1 枚で
else if (part == "bottom_one") bottom_whole(); // 同：底の箱を 1 個で
else if (part == "top_l") translate([0, 0, top_t]) rotate([180, 0, 0]) top_half(-1);
else if (part == "top_r") translate([0, 0, top_t]) rotate([180, 0, 0]) top_half(1);
else if (part == "bottom_l") bottom_half(-1);
else if (part == "bottom_r") bottom_half(1);
else if (part == "joiner") joiner();
else if (part == "knob_base") knob_base();
else if (part == "knob_shell") translate([0, 0, -(hinge_z - 2.5)]) knob_shell(); // 開いた側を下に。中はサポートあり
else if (part == "thumb_bar") translate([0, 0, bar_t]) rotate([180, 0, 0]) thumb_bar();
else if (part == "thumb_bar_x2") for (y = [0, 24]) translate([0, y, bar_t]) rotate([180, 0, 0]) thumb_bar();
else if (part == "palm") palm();
else if (part == "assembly") assembly();
