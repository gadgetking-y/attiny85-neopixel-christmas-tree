# ATtiny85 NeoPixel Christmas Tree Lamp

Digispark（ATtiny85）と Adafruit NeoPixel Stick（8 × 5050 RGB LED）を使った、卓上サイズの平面クリスマスツリー型イルミネーションランプです。

![完成イメージ](./concept_lit.jpg)

## 特徴

- **上品なクリスマスカラー演出（緑 → 赤 → 白）**
  - 混色を一切行わず、純粋な **緑・赤・白** の3色だけで順番に移り変わります。
  - 隣り合う LED のコントラストを最小限に抑え、8個全体が一体感のある1本の光の帯として穏やかに波打ちながら変化します。
  - 浮動小数点演算（`float` / `sin`）を使わない整数演算のみで実装しているため、ATtiny85 の限られた Flash / SRAM でも余裕をもって動作します。
- **片面発光 LED に最適化した薄型・平面ライトボックス構造**
  - 奥行き 22 mm の薄型ツリー内部に NeoPixel Stick を正面向きで縦配置し、15.6 mm の拡散距離＋厚さ 1.0 mm の前面ディフューザー板で LED の粒感のない滑らかな面発光を実現しています。
  - **全4パーツともサポート材不要・ネジ不要**で、既存のジャンパワイヤをはんだ付けし直さずにそのまま台座内に収納できます。
  - Digispark を **90° 縦置き** にして 6pin / 3pin コネクタを水平方向へ逃がすことで、台座の高さを **32 mm** に抑え、USB コネクタがツリーの裏側からスッキリ出るレイアウトになっています。

---

## 部品表（BOM）

### 電子部品

| 品名 | 仕様・型番の例 | 数量 | 備考 |
| :--- | :--- | :---: | :--- |
| マイコンボード | Digispark（ATtiny85、USB Type-A プラグ一体型） | 1 | 6pin メスヘッダ・3pin ソケット実装 |
| LED スティック | Adafruit NeoPixel Stick - 8 × 5050 RGB LED（WS2812B / PID 1426 相当） | 1 | 約 51.1 × 10.2 mm、3pin ヘッダ実装 |
| ジャンパワイヤ | オス–メス（長さ 約 15〜20 cm） | 3 本 | 赤（5V）・青（GND）・黄（DIN）など |
| 電源・ケーブル | USB Type-A 延長ケーブル ＋ 5V USB 電源アダプタ（またはモバイルバッテリー） | 1 式 | 背面 USB 窓から直接接続 |

### 3D プリント部品（全4パーツ・サポート材不要）

| パーツ名 | STL ファイル | FreeCAD ファイル | 寸法 (mm) | 数量 | 推奨フィラメント |
| :--- | :--- | :--- | :---: | :---: | :--- |
| 台座本体 | `stl/base_box.stl` | `freecad/base_box.FCStd` | 94.0 × 48.0 × 32.0 | 1 | 茶色・黒・深緑など PLA |
| 台座の上蓋 | `stl/base_lid.stl` | `freecad/base_lid.FCStd` | 88.3 × 43.4 × 6.4 | 1 | 台座と同色または白 PLA |
| 平面ツリー本体 | `stl/tree_body.stl` | `freecad/tree_body.FCStd` | 87.2 × 99.3 × 21.0 | 1 | **白 PLA 推奨**（内面反射用） |
| 前面ディフューザー | `stl/tree_face.stl` | `freecad/tree_face.FCStd` | 87.2 × 99.3 × 4.0 | 1 | **白 PLA（必須）** |

> ※ 4パーツを組み立てた完成状態の FreeCAD データは `freecad/christmas_tree_case_assembly.FCStd` に収録しています。

---

## 配線

| Digispark (ATtiny85) | NeoPixel Stick | 配線色（例） |
| :---: | :---: | :---: |
| `5V` | `5VDC` | 赤 |
| `GND` | `GND` | 青 |
| `P0` (`PB0`) | `DIN` | 黄 |

---

## ファイル構成

```text
.
├── atiny85_neopixel.ino          # ATtiny85 / Digispark 用 Arduino スケッチ
├── christmas_tree_case.scad      # OpenSCAD パラメトリック 3D モデル
├── stl/                          # 3D プリント用 STL ファイル
│   ├── base_box.stl
│   ├── base_lid.stl
│   ├── tree_body.stl
│   └── tree_face.stl
├── freecad/                      # 編集用 FreeCAD ネイティブ B-Rep (.FCStd)
│   ├── christmas_tree_case_assembly.FCStd
│   ├── base_box.FCStd
│   ├── base_lid.FCStd
│   ├── tree_body.FCStd
│   └── tree_face.FCStd
├── concept_lit.jpg               # 点灯時の完成イメージ図
├── preview_3d.png                # 3D モデル外観プレビュー
├── preview_cutaway.png           # 台座内部の断面プレビュー
└── preview_rear.png              # 背面（USB ポート側）プレビュー
```

---

## ファームウェアの書き込みと調整

1. Arduino IDE のライブラリマネージャから **`Adafruit NeoPixel`** をインストールします。
2. ボード設定で **Digispark (Default - 16.5mhz)**（単体 ATtiny85 の場合は **8 MHz** または **16 MHz internal**）を選択し、`atiny85_neopixel.ino` を書き込みます。
3. 明るさや動きは `atiny85_neopixel.ino` 冒頭の定数で調整できます。

| 定数 | デフォルト値 | 説明 |
| :--- | :---: | :--- |
| `LED_PIN` | `0` | NeoPixel の DIN 接続ピン（`0` = P0 / PB0） |
| `MAX_BRIGHTNESS` | `42` | 最大輝度（0〜255）。裸 LED では `42`、**白 PLA ケース装着時は `90〜130` 推奨** |
| `WHITE_SCALE` | `150` | 白の輝度補正（赤・緑と見た目の明るさを揃える係数） |
| `COLOR_SPEED` | `1` | 色の移り変わり速度（`1` で 1色約 6.4秒・3色 1周約 19秒） |
| `LED_PHASE_SHIFT` | `10` | 隣り合う LED 間の位相差（`0` で 8個完全同時変化） |
| `WAVE_MIN` | `140` | 同じ色の中を流れる光のうねりの最小輝度比（0〜255） |

---

## 3D プリントと組み立て手順

### 推奨スライサー設定
- **ノズル / レイヤー高**: 0.4 mm ノズル / 0.2 mm レイヤー高
- **サポート材**: **すべて不要（OFF）**
- **印刷向き**:
  - `base_box.stl` / `base_lid.stl`: 底面を下にしてそのまま配置
  - `tree_body.stl`: 背面（平らな面）を下にして寝かせて配置
  - `tree_face.stl`: 正面（平らな面）を下にして寝かせて配置（インフィル 100%・底面レイヤーがそのまま美しい拡散面になります）
- **公差調整**: プリンタの個体差ではめ合いがキツい／緩い場合は、`christmas_tree_case.scad` の `tol`（現在 `0.25` mm）や `face_tol`（現在 `0.40` mm）を調整して再出力してください。

### 組み立て手順

| 外観プレビュー | 背面（USB ポート） | 内部断面 |
| :---: | :---: | :---: |
| ![外観](./preview_3d.png) | ![背面](./preview_rear.png) | ![断面](./preview_cutaway.png) |

1. **`tree_body` に NeoPixel Stick をセット**: 内壁中央のレールに NeoPixel Stick を **LED 発光面が正面を向くように** 収め、コネクタと配線を下の幹トンネルから引き出します。
2. **`tree_face` をはめる**: 正面から `tree_face` をパチッと差し込みます。
3. **`base_lid` を通す**: ツリーの幹を `base_lid` の長方形スロットに差し込みます（指掛け穴がある広い余白側がツリーの裏側になります）。
4. **`base_box` に Digispark をセット**: Digispark を **90° 縦置き（ピン側を左＝中央向き、3pin ソケット側を下）** にして背面右寄りの縦溝へ差し込み、USB プラグを裏側の窓へ向けます。
5. **配線を収めて蓋を閉じる**: ジャンパワイヤの余長を台座内の左側・中央の空間へ丸めて収め、`base_lid` ごとツリーを台座に載せれば完成です。裏側の USB 窓から延長ケーブルを挿して点灯させます。

---

## License

This project (Arduino firmware, OpenSCAD source, STL, and FreeCAD models) is licensed under the [MIT License](./LICENSE).

