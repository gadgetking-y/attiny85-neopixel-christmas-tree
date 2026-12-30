// ============================================================================
// Flat Christmas Tree Lightbox Case for Digispark (ATtiny85) + NeoPixel Stick 8
// ----------------------------------------------------------------------------
// 片面発光 NeoPixel Stick に最適化した薄型・平面クリスマスツリー型ケース
// 4パーツ構成（すべてサポート材不要・ネジ不要・ジャンパワイヤそのまま収納可能）
//   1. base_box  : 横長スリム台座（Digispark保持・背面USB窓・ジャンパ収納）
//   2. base_lid  : 台座の上蓋（ツリー幹の差し込みスロット付き）
//   3. tree_body : 平面ツリー本体（背面＋側面枠・LEDレール一体 / 寝かせて印刷）
//   4. tree_face : 前面ディフューザー板（厚さ1.0mm / 正面を下にして寝かせて印刷）
//
// 使い方 (OpenSCAD):
//   PART = "assembly" | "cutaway" | "exploded" | "base_box" | "base_lid" | "tree_body" | "tree_face"
// ============================================================================

PART = "assembly";

$fn = 64;

// ----------------------------------------------------------------------------
// 印刷公差 (プリンタに合わせて 0.20〜0.35 mm で調整可)
// ----------------------------------------------------------------------------
tol = 0.25;

// ----------------------------------------------------------------------------
// 実測ハードウェア寸法 (mm)
// ----------------------------------------------------------------------------
// Adafruit NeoPixel Stick 8x5050 (PID 1426)
stick_len       = 51.1;   // 基板長さ
stick_w         = 10.2;   // 基板幅
stick_pcb_t     = 1.6;    // 基板厚さ
stick_total_t   = 3.4;    // 基板 + 5050 LED 厚さ
dupont_w        = 7.8;    // 3ピン・デュポンコネクタ幅
dupont_t        = 2.8;    // デュポンコネクタ厚さ

// Digispark (ATtiny85 USB PCB直結型)
digi_w          = 18.2;   // 本体基板幅
digi_body_len   = 18.5;   // USB舌部を除く本体長さ
digi_usb_w      = 12.2;   // USB Type-A PCBプラグ幅
digi_usb_len    = 9.5;    // USBプラグ突き出し長さ
digi_pcb_t      = 2.2;    // PCB厚さ
digi_seat_z     = 4.5;    // 縦置き時の底上げ高さ (縦向きUSBメスコネクタが机に当たらない高さ)
digi_x_offset   = 28.0;   // 背面右寄りに縦置き (ピン・20mmコネクタを左の広い空間へ水平出し)

// ----------------------------------------------------------------------------
// 横長スリム台座 (base_box) 寸法
// ※ 上蓋 (base_lid) との嵌合寸法 (base_w, base_d, base_wall, base_corner_r) は固定
// ----------------------------------------------------------------------------
base_w          = 94.0;   // 幅 (X) — 既存の base_lid と完全互換
base_d          = 48.0;   // 奥行き (Y) — 既存の base_lid と完全互換
base_h          = 32.0;   // 高さ (Z) — 縦置きDigisparkでスリムな低背を実現!
base_corner_r   = 10.0;   // 四隅の角丸半径
base_wall       = 2.6;    // 側壁厚
base_floor      = 2.4;    // 底厚
lid_t           = 2.4;    // 上蓋の厚さ
lid_recess      = 1.6;    // 上蓋の落とし込み深さ

// ----------------------------------------------------------------------------
// 平面クリスマスツリー本体 (tree_body / tree_face) 寸法
// ----------------------------------------------------------------------------
tree_depth      = 22.0;   // ツリーの薄さ (Y方向奥行き)
tree_back_t     = 2.0;    // 背面壁の厚さ (後ろへの光漏れを抑えて反射)
tree_side_wall  = 2.0;    // 側面壁の厚さ
face_t          = 1.0;    // 前面ディフューザー板の厚さ (0.2mm×5層で均一拡散)
face_tol        = 0.40;   // tree_face はめ込み用クリアランス (角膨らみでもスッと入る余裕)
face_lip_h      = 3.0;    // 前面ディフューザー裏側のはめ込みリブ高さ
face_lip_t      = 1.5;    // はめ込みリブの厚さ

trunk_w         = 24.0;   // 幹の幅
trunk_vis_h     = 7.0;    // 上蓋から見える幹の高さ
trunk_insert_h  = 6.5;    // 上蓋へ差し込む足の深さ (蓋厚2.4mm + 下へ約4mm)

// ツリーのY配置: ベース中心(0)より少し手前に配置し、背面のDigisparkと完全分離
// 背面外周 = tree_y_back, 正面外周 = tree_y_back - tree_depth
tree_y_back     = 2.0;    // ツリー背面 Y=+2.0mm 〜 正面 Y=-20.0mm (ベース端は-24mm)

// NeoPixel Stick の Z 開始位置 (上蓋上面 z=0 を基準に +12mm 〜 +63.1mm に配置)
stick_z_start   = 12.0;

// ============================================================================
// 2D ヘルパー形状
// ============================================================================

// 角丸長方形 (中心原点)
module rounded_rect_2d(w, d, r) {
  hull() {
    for (sx = [-1, 1], sy = [-1, 1]) {
      translate([sx * (w / 2 - r), sy * (d / 2 - r)])
        circle(r = r);
    }
  }
}

// 4段クリスマスツリーの外形シルエット (2D: X=横幅, Y=高さ、蓋上面 Y=0 基準)
// 枝先をわずかに丸めて上品なモダン・クリスマスツリーに
module tree_silhouette_2d() {
  // 右半分の輪郭点 (上端から下へ)
  right_pts = [
    [ 0.0, 94.0],   // 頂点
    [19.0, 67.0],   // 1段目 枝先
    [10.5, 69.5],   // 1段目 くびれ
    [29.5, 46.5],   // 2段目 枝先
    [18.5, 49.5],   // 2段目 くびれ
    [39.0, 26.5],   // 3段目 枝先
    [26.0, 29.5],   // 3段目 くびれ
    [45.5,  7.0],   // 4段目 枝先 (全幅 91mm)
    [trunk_w / 2, trunk_vis_h]  // 幹の付け根
  ];
  left_pts = [
    for (i = [len(right_pts) - 1 : -1 : 1])
      [-right_pts[i][0], right_pts[i][1]]
  ];
  // 角丸加工 (枝先を優しく r=1.6mm 丸める)
  offset(r = 1.6)
    offset(delta = -1.6)
      polygon(concat(right_pts, left_pts));
}

// 幹（トランク）を含めたツリー全体の外形 (2D)
module tree_with_trunk_2d() {
  union() {
    tree_silhouette_2d();
    // 幹本体 (露出部 + ベース差し込み部)
    translate([-trunk_w / 2, -trunk_insert_h])
      square([trunk_w, trunk_vis_h + trunk_insert_h + 4.0]);
  }
}

// ツリー内部の空洞シルエット (2D: 側面壁 tree_side_wall を引いた内側)
module tree_cavity_2d(wall = tree_side_wall) {
  union() {
    offset(r = -wall)
      tree_silhouette_2d();
    // 幹内部の配線トンネル (幅 14mm: コネクタ7.8mm + ケーブルが余裕で通る)
    translate([-7.0, -trunk_insert_h - 1.0])
      square([14.0, trunk_vis_h + trunk_insert_h + 10.0]);
  }
}

// ============================================================================
// PART 1: base_box (ロープロファイル横長台座 — 底面を下にしてサポート不要)
// ※ 既存 base_lid と完全互換・Digispark縦置き(コネクタ水平出し)で低背 32mm を実現
// ============================================================================
module base_box() {
  inner_w      = base_w - 2 * base_wall;
  inner_d      = base_d - 2 * base_wall;
  inner_r      = max(2.0, base_corner_r - base_wall);
  lid_seat_z   = base_h - lid_recess - lid_t;   // 蓋の受け段差高さ (= 28.0mm)
  usb_win_w    = 12.5;                          // 縦向きUSBメスコネクタ外装(約10mm厚)が余裕で入る幅
  usb_win_z0   = base_floor + 0.2;              // 底板直上(2.6mm)から開口
  usb_win_h    = 19.0;                          // 垂直部 (2.6 .. 21.6mm) + 45°三角屋根(27.85mm)

  difference() {
    // 外殻
    linear_extrude(height = base_h)
      rounded_rect_2d(base_w, base_d, base_corner_r);

    // 内部くり抜き (底面から lid_seat_z まで、上蓋受けリム 1.6mm を残す)
    translate([0, 0, base_floor])
      linear_extrude(height = lid_seat_z - base_floor + 0.1)
        rounded_rect_2d(inner_w - 3.2, inner_d - 3.2, max(2.0, inner_r - 1.6));

    // 上蓋のはめ込み段差 (lid_seat_z から上端まで — 既存の base_lid と完全互換)
    translate([0, 0, lid_seat_z])
      linear_extrude(height = base_h - lid_seat_z + 1.0)
        rounded_rect_2d(inner_w, inner_d, inner_r);

    // 背面(+Y右寄り)の縦向き USB ポート窓 (45°三角屋根でサポート材完全不要!)
    translate([digi_x_offset, base_d / 2 - base_wall - 2.0, usb_win_z0])
      rotate([-90, 0, 0])
        linear_extrude(height = base_wall + 4.5)
          polygon([
            [-usb_win_w / 2,  0],
            [ usb_win_w / 2,  0],
            [ usb_win_w / 2, -usb_win_h],
            [ 0,             -(usb_win_h + usb_win_w / 2)],
            [-usb_win_w / 2, -usb_win_h]
          ]);
  }

  // --- 内部の Digispark 縦置きホルダー (+Y 背面右寄り、6pin/3pin水平出し設計) ---
  // 基板(厚さ2.2mm)は X = digi_x_offset 中心に縦立ち、裏面が +X、ピン面が -X を向く
  slot_t       = 4.2;                           // 基板2.2mm + 裏ハンダ余裕2.0mm のゆったり溝幅
  guide_len    = 19.3;                          // 基板長18.5mm + 0.8mm
  usb_relief_y = 2.8;                           // 背面内壁から2.8mm逃がし、USBメスコネクタが奥まで挿さる
  seat_front_y = base_d / 2 - base_wall - guide_len;
  seat_back_y  = base_d / 2 - base_wall - usb_relief_y;
  back_wall_x  = digi_x_offset + slot_t / 2;    // +X側(裏面側)ガイド壁の内面
  front_lip_x  = digi_x_offset - slot_t / 2;    // -X側(ピン側)低い縁の内面

  intersection() {
    translate([0, 0, base_floor - 0.2])
      linear_extrude(height = lid_seat_z)
        rounded_rect_2d(inner_w, inner_d, inner_r);
    union() {
      // 1. 底受けレール (基板下端を digi_seat_z = 4.5mm で受ける)
      translate([front_lip_x - 1.8, seat_front_y - 2.2, base_floor - 0.1])
        cube([slot_t + 3.8, seat_back_y - (seat_front_y - 2.2), digi_seat_z - base_floor + 0.1]);

      // 2. 裏面側(+X側)の縦ガイド壁 (基板裏面を支える、ハンダ逃げのため溝幅4.2mm確保)
      translate([back_wall_x, seat_front_y - 2.2, digi_seat_z - 0.1])
        cube([2.0, seat_back_y - (seat_front_y - 2.2), 14.0]);

      // 3. ピン側(-X側)の低い抜け止め縁 (高さわずか 2.0mm のみ: 3pin/6pinに絶対に当たらない!)
      translate([front_lip_x - 1.8, seat_front_y - 2.2, digi_seat_z - 0.1])
        cube([1.8, seat_back_y - (seat_front_y - 2.2), 2.0]);

      // 4. 前面ストッパー (USB挿し込みの力を受ける縦柱: 基板エッジ側のみに配置し6pinを回避!)
      translate([front_lip_x, seat_front_y - 2.2, digi_seat_z - 0.1])
        cube([slot_t + 2.0, 2.2, 16.0]);
    }
  }
}

// ============================================================================
// PART 2: base_lid (台座の上蓋 — 平らに置いてサポート不要)
// ============================================================================
module base_lid() {
  lid_w = base_w - 2 * base_wall - 2 * tol;
  lid_d = base_d - 2 * base_wall - 2 * tol;
  lid_r = max(2.0, base_corner_r - base_wall - tol);

  slot_w = trunk_w + 2 * tol;
  slot_d = tree_depth + 2 * tol;
  slot_y_center = tree_y_back - tree_depth / 2;

  difference() {
    linear_extrude(height = lid_t)
      rounded_rect_2d(lid_w, lid_d, lid_r);

    // ツリーの幹を差し込む長方形スロット
    translate([-slot_w / 2, slot_y_center - slot_d / 2, -0.5])
      cube([slot_w, slot_d, lid_t + 1.0]);

    // 取り外し用の小さな指掛け穴 (正面から見えない背面側1箇所)
    translate([lid_w / 2 - 7.0, lid_d / 2 - 5.5, -0.5])
      cylinder(h = lid_t + 1.0, r = 2.0);
  }

  // ツリー差し込みガイド襟 (蓋の裏側に4mm垂らして、ツリーがグラつかず垂直に立つ!)
  difference() {
    translate([-(slot_w / 2 + 2.0), slot_y_center - (slot_d / 2 + 2.0), -4.0])
      cube([slot_w + 4.0, slot_d + 4.0, 4.1]);
    translate([-slot_w / 2, slot_y_center - slot_d / 2, -4.5])
      cube([slot_w, slot_d, 5.0]);
  }
}

// ============================================================================
// PART 3: tree_body (平面ツリー本体 — 背面を下にして寝かせて印刷・サポート不要)
// ※ 印刷座標系: XY平面 = ツリーの正面シルエット、Z = 0(背面外) .. tree_depth(前面端)
// ============================================================================
module tree_body_print() {
  rail_w       = stick_w + 2 * tol;    // 10.7mm
  rail_wall_t  = 1.8;
  rail_h       = 4.2;                  // PCB(1.6mm) + LED(1.8mm) をしっかり横保持
  body_h       = tree_depth - face_t;  // 側面枠の立ち上がり (前面板1.0mm分を除く = 21.0mm)

  union() {
    // 1. 背面プレート (全体シルエット)
    linear_extrude(height = tree_back_t)
      tree_with_trunk_2d();

    // 2. 側面外周壁 (ツリー＋幹の外周を立ち上げ)
    translate([0, 0, tree_back_t - 0.1])
      linear_extrude(height = body_h - tree_back_t + 0.1)
        difference() {
          tree_with_trunk_2d();
          tree_cavity_2d(tree_side_wall);
        }

    // 3. NeoPixel Stick 保持レール (背面内壁中央に一体造形、寝かせて印刷でサポート不要!)
    //    LED スティックを上からポンと嵌めるだけ
    translate([0, stick_z_start, tree_back_t - 0.1]) {
      // 左右のガイド壁
      for (sx = [-1, 1]) {
        translate([sx * (rail_w / 2 + rail_wall_t / 2) - rail_wall_t / 2, 0, 0])
          cube([rail_wall_t, stick_len + 1.0, rail_h]);
      }
      // 上端ストッパー
      translate([-(rail_w / 2 + rail_wall_t), stick_len + 0.4, 0])
        cube([rail_w + 2 * rail_wall_t, 1.8, rail_h]);
      // 下端ストッパー (両端 1.2mm だけ受けて、中央のデュポンコネクタ 7.8mm はそのまま下へ抜ける!)
      for (sx = [-1, 1]) {
        translate([sx * (dupont_w / 2 + 0.6 + 1.4) - 1.4, -1.8, 0])
          cube([2.8, 1.8, rail_h]);
      }
    }
  }
}

// ============================================================================
// PART 4: tree_face (前面ディフューザー板 — 正面を下にして寝かせて印刷・サポート不要)
// ※ 印刷座標系: Z = 0 がビルドプレートに接する美しい正面！
// ※ tree_cavity_2d() を直接基準にして全周クリアランス face_tol(0.40mm)＋先端面取りを確保
// ============================================================================
module tree_face_rib_ring_2d(clearance, thickness) {
  // 幹の壁と干渉しないよう Y >= 11.5 の葉エリア内のみ、さらに外角を丸めて引っかかり防止
  difference() {
    offset(r = 1.2)
      offset(r = -1.2)
        intersection() {
          offset(r = -clearance)
            tree_cavity_2d(tree_side_wall);
          translate([-60, 11.5])
            square([120, 100]);
        }
    offset(r = -(clearance + thickness))
      tree_cavity_2d(tree_side_wall);
  }
}

module tree_face_print() {
  lead_h = 1.0;  // 先端の差し込みガイド段差高さ

  union() {
    // 1. 均一な 1.0mm 厚ディフューザー板 (正面シルエット＋幹)
    linear_extrude(height = face_t)
      tree_with_trunk_2d();

    // 2. 裏面のはめ込みリブ (本嵌合部: クリアランス 0.40mm)
    translate([0, 0, face_t - 0.1])
      linear_extrude(height = (face_lip_h - lead_h) + 0.1)
        tree_face_rib_ring_2d(face_tol, face_lip_t);

    // 3. リブ先端の差し込みガイド (クリアランス 0.75mm に細めてスッと吸い込まれる!)
    translate([0, 0, face_t + (face_lip_h - lead_h) - 0.1])
      linear_extrude(height = lead_h + 0.1)
        tree_face_rib_ring_2d(face_tol + 0.35, face_lip_t - 0.35);
  }
}

// 組み立て座標系へ回転した tree_body / tree_face
module tree_body_assembled() {
  lid_top_z = base_h - lid_recess;
  translate([0, tree_y_back, lid_top_z])
    rotate([90, 0, 0])
      tree_body_print();
}

module tree_face_assembled() {
  lid_top_z = base_h - lid_recess;
  // 正面(Z=0)を Y = tree_y_back - tree_depth に合わせて +Y 方向へリブを向ける
  translate([0, tree_y_back - tree_depth, lid_top_z])
    rotate([-90, 0, 0])
      mirror([0, 1, 0])
        tree_face_print();
}

// ============================================================================
// モックアップ用ダミーHW (プレビュー確認用 — STL出力には含まれない)
// ============================================================================
module dummy_hardware() {
  lid_top_z    = base_h - lid_recess;
  digi_front_y = base_d / 2 - base_wall - digi_body_len;
  stick_back_y = tree_y_back - tree_back_t;

  // NeoPixel Stick (背面内壁に密着、LED発光面は正面 -Y 向き!)
  color([0.15, 0.15, 0.15])
    translate([-stick_w / 2, stick_back_y - stick_pcb_t, lid_top_z + stick_z_start])
      cube([stick_w, stick_pcb_t, stick_len]);
  for (i = [0 : 7]) {
    color([0.98, 0.98, 0.98])
      translate([-2.5, stick_back_y - stick_total_t, lid_top_z + stick_z_start + 1.8 + i * 6.35])
        cube([5.0, 1.8, 5.0]);
  }
  // 下向きデュポンコネクタ (幹のトンネルを通ってベース内部へ)
  color([0.1, 0.1, 0.1])
    translate([-dupont_w / 2, stick_back_y - dupont_t, lid_top_z + stick_z_start - 14.0])
      cube([dupont_w, dupont_t, 14.0]);

  // Digispark (背面右寄りに縦置き、USBプラグが縦向きに後ろへ露出、コネクタ類は左(-X)へ水平出し!)
  color([0.12, 0.12, 0.15]) {
    // 縦置き本体基板 (X:2.2mm, Y:18.5mm, Z:18.2mm)
    translate([digi_x_offset - digi_pcb_t / 2, digi_front_y, digi_seat_z])
      cube([digi_pcb_t, digi_body_len, digi_w]);
    // 縦向き USB プラグ部 (下端から約2mm上)
    translate([digi_x_offset - digi_pcb_t / 2, digi_front_y + digi_body_len, digi_seat_z + 2.0])
      cube([digi_pcb_t, digi_usb_len, digi_usb_w]);
  }
  // 6pin メスヘッダ(8.5mm) + 20mm コネクタ (左 -X 方向へ水平出し!)
  color([0.2, 0.2, 0.2])
    translate([digi_x_offset - digi_pcb_t / 2 - 28.5, digi_front_y, digi_seat_z + 1.0])
      cube([28.5, 3.0, 15.5]);
  // 3pin ソケット(7mm) + 20mm 熱収縮チューブコネクタ (左 -X 方向へ水平出し!)
  color([0.25, 0.25, 0.3])
    translate([digi_x_offset - digi_pcb_t / 2 - 27.0, digi_front_y + 5.0, digi_seat_z + 1.0])
      cube([27.0, 8.0, 3.5]);
}

// ============================================================================
// 出力切替
// ============================================================================
if (PART == "base_box") {
  base_box();
} else if (PART == "base_lid") {
  base_lid();
} else if (PART == "tree_body") {
  tree_body_print();
} else if (PART == "tree_face") {
  tree_face_print();
} else if (PART == "assembly") {
  color([0.35, 0.22, 0.14]) base_box();
  color([0.42, 0.28, 0.18])
    translate([0, 0, base_h - lid_recess - lid_t])
      base_lid();
  color([0.92, 0.94, 0.95]) tree_body_assembled();
  color([0.98, 0.99, 1.0, 0.65]) tree_face_assembled();
  dummy_hardware();
} else if (PART == "exploded") {
  color([0.35, 0.22, 0.14]) base_box();
  color([0.42, 0.28, 0.18])
    translate([0, 0, base_h - lid_recess - lid_t + 16])
      base_lid();
  color([0.92, 0.94, 0.95])
    translate([0, 0, 32])
      tree_body_assembled();
  color([0.98, 0.99, 1.0, 0.85])
    translate([0, -24, 32])
      tree_face_assembled();
  translate([0, 0, 32])
    dummy_hardware();
} else if (PART == "cutaway") {
  difference() {
    union() {
      color([0.35, 0.22, 0.14]) base_box();
      color([0.42, 0.28, 0.18])
        translate([0, 0, base_h - lid_recess - lid_t])
          base_lid();
      color([0.90, 0.93, 0.95]) tree_body_assembled();
      color([0.98, 0.99, 1.0]) tree_face_assembled();
    }
    translate([0, -60, -5])
      cube([80, 120, 160]);
  }
  dummy_hardware();
}
