// Lunar Trails 専用コントローラー A 案の筐体（OpenSCAD、印刷用）
//
//   奥のレーンをマウス型のつまみが滑る（100mm スライドボリューム）。つまみの上を押すとクリック。
//   S D F / J K L は手首の角度に合わせて 12° のハの字。キーの手前に親指で押す弓なりのバー 2 本。手前に手のひらを置く台。
//
//        ════════(つまみ)════════
//     [S] [D] [F]          [J] [K] [L]
//       ( バー )            ( バー )
//     (手のひら)            (手のひら)
//
// Zortrax M200 Plus（200×200mm）にラフトごと載るよう、本体は 188 × 139mm に収めてある。
// part を変えて 1 つずつ STL に書き出す（README の「STL の書き出し」）。
//   "top"         天板（上面をベッドに向けて刷る。ネジの台が上を向くのでサポートは レーンのくぼみだけ）
//   "bottom"      底の箱
//   "knob_base"   つまみの下半分（スライドボリュームのレバーに差す。中にマイクロスイッチ）
//   "knob_shell"  つまみの上半分（押すとクリック。後ろを軸にして前が沈む）
//   "thumb_bar"   親指のバー（2 本刷る。左右共通）
//   "palm"        手のひらの台（2 個刷る。色を変えて刷り、天板のくぼみに貼る）
//   "assembly"    組み上がりの確認用（印刷しない）
part = "assembly";

/* [全体] */
W = 188;                 // 横幅（ベッド 200mm − ラフトの余白）
H = 30;                  // 高さ（天板の上面まで）
top_t = 4;               // 天板の厚さ
plate_t = 1.5;           // スイッチのツメが掛かる部分の厚さ（MX は 1.5mm）
wall = 2.4;
floor_t = 2.4;

/* [キー] */
tilt = 12;               // ハの字の角度
group_x = 48;            // 左右のキーのまとまりの中心（真ん中から）
group_y = 8;             // 同じく前後
key_pitch = 22;          // キーの間隔
mid_up = 3;              // 中指のキー（D・K）を奥へずらす量

/* [親指のバー] */
thumb_off = [-14, -27];  // まとまりの中心からのバーの位置（左手側。右は左右反転）
thumb_rot = 6;           // バーの向き
thumb_r = 120;           // バーの弓なりの半径（大きいほどまっすぐ）
thumb_span = 8;          // バーの長さ（弧の片側の角度）
thumb_w = 15;            // バーの幅
thumb_sw = 5;            // バーの下の 2 個のスイッチの位置（弧の角度）
bar_t = 4.5;             // バーの厚さ

/* [手のひらの台] */
palm_x = 48;
palm_y = -50;
palm_r = 34;             // 台の半径（左右）。前後はこの 0.62 倍
palm_h = 4.4;            // 天板から出る高さ
palm_pocket = 0;         // 天板のくぼみの深さ（0 ならくぼみなし。天板を裏返して刷るので、くぼみはサポートが要る）

/* [レーンとスライドボリューム] */
rail_y = 48;             // レーンの中心の前後位置
rail_len = 150;          // レーン（くぼみ）の長さ
rail_w = 28;             // レーンの幅
rail_depth = 1.5;        // レーンのくぼみの深さ
travel = 100;            // つまみが動く距離
// ↓ スライドボリュームの寸法。初期値は Bourns PTB0143-2010BPB103（100mm、B10K、レバー 10mm）。ほかの部品なら合わせる
fader_len = 128;         // 本体の長さ
fader_body_w = 16;       // 本体の幅
fader_lever_w = 4;       // レバーの幅（左右）
fader_lever_t = 1.2;     // レバーの厚さ（前後）
fader_lever_h = 10;      // 取り付け面からレバーの先まで
fader_hole_spacing = 120; // 取り付けネジ穴の間隔
fader_screw_d = 3.2;     // 取り付けネジ（M3）を通す穴

/* [つまみ] */
knob_w = 32;             // 幅（左右）
knob_l = 40;             // 長さ（前後）
knob_h = 16;             // 高さ
knob_split = 5;          // 下半分と上半分の分かれ目の高さ
knob_gap = 0.6;          // 上半分が沈めるすき間
knob_float = 0.6;        // つまみの底とレーンの床のすき間
lever_in = 6;            // レバーをつまみに差し込む深さ
shell_t = 1.6;
// マイクロスイッチ（オムロン D2F 系）。買った部品に合わせる
msw = [12.8, 5.8, 6.5];  // 長さ・幅・高さ（レバーの出っ張りは含まない）
msw_y = 8;               // つまみの中のスイッチの前後位置（前寄り。軸から遠いほど軽く押せる）
pin_d = 1.9;             // 上半分の軸。1.75mm のフィラメントを差して軸にする

/* [Pico] */
pico_c = [66.1, 30.5];   // Pico の中心。横向きに置いて USB を右の壁に向ける
standoff_h = 4;

/* [ネジ] */
screw_pts = [[-84, 0], [78, -14], [-84, 50], [58, 60], [-58, -60], [58, -60], [0, 28]];
boss_len = 6;            // 天板の下に出るネジの台（中に M3 インサート）
insert_d = 4.2;          // M3 熱圧入インサートの穴
insert_l = 5.5;

$fn = 48;

// ---- 外形 ----

module outline_2d() {
    intersection() {
        hull() {
            translate([0, 30]) offset(r = 14) square([W - 28, 74 - 28], center = true);
            translate([0, -42]) offset(r = 24) square([W - 24 - 48, 60 - 48], center = true);
        }
        translate([0, -260]) circle(r = 340, $fn = 400); // 奥の縁は月の輪郭の弧
    }
}

// まとまりの中のキー i（-1, 0, 1）の位置
module at_group(sx) translate([sx * group_x, group_y]) rotate([0, 0, -sx * tilt]) children();
module at_key(sx, i) at_group(sx) translate([sx * i * key_pitch, i == 0 ? mid_up : 0]) children();
module at_bar(sx) at_group(sx) translate([sx * thumb_off[0], thumb_off[1]]) rotate([0, 0, sx * thumb_rot]) children();
function arc_pt(b) = [-thumb_r * sin(b), -thumb_r * (1 - cos(b))];
module at_bar_switch(sx, s) at_bar(sx) translate(arc_pt(s * thumb_sw)) rotate([0, 0, s * thumb_sw]) children();

module bar_2d() for (a = [-thumb_span : 1 : thumb_span - 1]) hull() for (b = [a, a + 1]) translate(arc_pt(b)) circle(d = thumb_w);

module palm_2d() scale([1, 0.62]) circle(r = palm_r, $fn = 96);

fader_face_z = H - rail_depth + knob_float + lever_in - fader_lever_h; // スライドボリュームの取り付け面の高さ
spacer_h = (H - top_t) - fader_face_z;                                   // 天板の下からスライドボリュームまでの台

assert(spacer_h >= 0, "スライドボリュームのレバーが短すぎます（fader_lever_h を見直す）");
assert(fader_face_z - 12 > floor_t, "スライドボリュームが底にぶつかります");

// ---- 天板 ----

module mx_hole() {
    translate([-7, -7, -1]) cube([14, 14, top_t + 2]);
    translate([-8, -8, -1]) cube([16, 16, top_t - plate_t + 1]);
}

module top() {
    difference() {
        union() {
            linear_extrude(height = top_t) outline_2d();
            // ネジの台（中に M3 インサート）
            for (p = screw_pts) translate([p[0], p[1], -boss_len]) cylinder(d = insert_d + 3.6, h = boss_len + 0.01);
            // スライドボリュームの台
            for (sx = [-1, 1]) translate([sx * fader_hole_spacing / 2, rail_y, -spacer_h])
                cylinder(d = 8, h = spacer_h + 0.01);
        }
        translate([0, 0, -H]) for (p = screw_pts) translate([p[0], p[1], H - boss_len - 0.01]) cylinder(d = insert_d, h = insert_l);
        translate([0, 0, top_t - H]) {
            // キーと親指のバーのスイッチ
            for (sx = [-1, 1]) {
                for (i = [-1 : 1]) at_key(sx, i) translate([0, 0, H - top_t]) mx_hole();
                for (s = [-1, 1]) at_bar_switch(sx, s) translate([0, 0, H - top_t]) mx_hole();
                // 手のひらの台のくぼみ
                if (palm_pocket > 0) translate([sx * palm_x, palm_y, H - palm_pocket]) linear_extrude(height = 2) offset(r = 0.2) palm_2d();
            }
            // レーンのくぼみ
            translate([0, rail_y, H - rail_depth]) linear_extrude(height = 2) offset(r = rail_w / 2) square([rail_len - rail_w, 0.01], center = true);
            // レバーとつまみの線を通す溝
            translate([0, rail_y, H - 10]) linear_extrude(height = 20) offset(r = 2.5) square([travel + fader_lever_w, 0.01], center = true);
            // スライドボリュームのネジ（皿ネジ。上から留める）
            for (sx = [-1, 1]) translate([sx * fader_hole_spacing / 2, rail_y, 0]) {
                translate([0, 0, H - 30]) cylinder(d = fader_screw_d, h = 40);
                translate([0, 0, H - rail_depth - 1.8]) cylinder(d1 = fader_screw_d, d2 = 6.4, h = 1.81);
            }
        }
    }
}

// ---- 底の箱 ----

module bottom() {
    inner_h = H - top_t;
    difference() {
        union() {
            difference() {
                linear_extrude(height = inner_h) outline_2d();
                translate([0, 0, floor_t]) linear_extrude(height = inner_h) offset(r = -wall) outline_2d();
            }
            // ネジの柱（天板の台の下まで）
            for (p = screw_pts) translate([p[0], p[1], 0]) cylinder(d = 8, h = inner_h - boss_len - 0.3);
            // Pico の柱
            for (dx = [-23.5, 23.5], dy = [-5.7, 5.7]) translate([pico_c[0] + dx, pico_c[1] + dy, 0]) cylinder(d = 5, h = floor_t + standoff_h);
        }
        // 下から M3 ネジ。頭は柱の中に沈める
        for (p = screw_pts) translate([p[0], p[1], -1]) {
            cylinder(d = 3.4, h = H);
            cylinder(d = 6.4, h = inner_h - boss_len - 0.3 - 5);
        }
        for (dx = [-23.5, 23.5], dy = [-5.7, 5.7]) translate([pico_c[0] + dx, pico_c[1] + dy, 2]) cylinder(d = 1.8, h = 10);
        // USB の穴（右の壁）
        translate([100, pico_c[1], floor_t + standoff_h + 2.5]) cube([40, 13, 9], center = true);
        // 手前の面のロゴ
        translate([0, -72 + 0.6, inner_h / 2 - 3]) rotate([90, 0, 0]) linear_extrude(height = 2)
            text("LUNAR TRAILS", size = 5.2, font = "Noto Sans CJK JP:style=Bold", halign = "center", spacing = 1.35);
    }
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
            for (s = [-1, 1]) translate(arc_pt(s * thumb_sw)) translate([0, 0, -3.8]) cylinder(d = 5.6, h = 3.81);
        }
        for (s = [-1, 1]) translate(arc_pt(s * thumb_sw)) rotate([0, 0, s * thumb_sw]) translate([0, 0, -3.81]) {
            translate([-2.1, -0.65, 0]) cube([4.2, 1.3, 4]);
            translate([-0.65, -2.1, 0]) cube([1.3, 4.2, 4]);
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
    color([0.12, 0.13, 0.19]) bottom();
    color([0.07, 0.08, 0.13]) translate([0, 0, H - top_t]) top();
    for (sx = [-1, 1]) {
        color([0.52, 0.53, 0.58]) translate([sx * palm_x, palm_y, H - palm_pocket]) palm();
        color([0.95, 0.94, 0.9]) at_bar(sx) translate([0, 0, H + 7]) thumb_bar();
        for (i = [-1 : 1]) at_key(sx, i) color([0.16, 0.18, 0.26]) translate([-9, -9, H + 6.6]) cube([18, 18, 7]);
    }
    kx = 20;
    translate([kx, rail_y, H - rail_depth + knob_float]) {
        color([0.12, 0.13, 0.19]) knob_base();
        color([0.95, 0.94, 0.9]) knob_shell();
    }
    color([0.4, 0.4, 0.45]) translate([0, rail_y, fader_face_z - 10]) cube([fader_len, fader_body_w, 20], center = true);
    color("green") translate([pico_c[0], pico_c[1], floor_t + standoff_h]) cube([51, 21, 1], center = true);
}

if (part == "top") translate([0, 0, top_t]) rotate([180, 0, 0]) top();
else if (part == "bottom") bottom();
else if (part == "knob_base") knob_base();
else if (part == "knob_shell") translate([0, 0, -(hinge_z - 2.5)]) knob_shell(); // 開いた側を下に。中はサポートあり
else if (part == "thumb_bar") translate([0, 0, bar_t]) rotate([180, 0, 0]) thumb_bar();
else if (part == "palm") palm();
else if (part == "assembly") assembly();
