#include <Adafruit_NeoPixel.h>

// ============================================================
// ハードウェア設定 (ATtiny85 + NeoPixel 8個)
// ※ ATtiny85 は必ず 8MHz または 16MHz (Internal) で書き込んでください
// ============================================================
#define LED_PIN         0     // NeoPixelのDINを接続するピン (0 = PB0 / 物理5番ピン)
#define NUM_LEDS        8     // NeoPixelの個数

// ============================================================
// 明るさ・アニメーション調整用パラメータ
// ============================================================
#define MAX_BRIGHTNESS  42    // 最大の明るさ (0〜255。裸LED用:42 / 白PLAケース装着時:90〜130推奨)
#define WHITE_SCALE     150   // 白の輝度補正 (赤・緑と見た目の明るさを揃える)

#define FRAME_DELAY_MS  25    // 更新間隔 (ms) 40fpsで滑らかに描画
#define COLOR_SPEED     1     // 色の進行速度 (1で1色あたり約6.4秒 / 3色1周約19秒)
#define LED_PHASE_SHIFT 10    // 隣り合うLED間の位相差 (小さくしてコントラストを最小限に)
#define WAVE_SPEED      3     // 同じ色の中を流れる光のうねり速度 (約2.1秒周期)
#define WAVE_SPREAD     20    // 光のうねりの隣同士のズレ (滑らかな1本の光の帯になる)
#define WAVE_MIN        140   // うねりの最小明るさ比率 (140 ≒ 55%〜100%で穏やかに波打つ)

// WS2812B系 (GRB, 800kHz) を想定
Adafruit_NeoPixel strip(NUM_LEDS, LED_PIN, NEO_GRB + NEO_KHZ800);

// 3色 (0:緑, 1:赤, 2:白) × 各256ステップ = 768ステップで1周
const uint16_t TOTAL_STEPS = 3 * 256;

uint16_t masterStep = 0;
uint8_t  wavePhase  = 0;

// 2次イージング (0 -> 255 をS字に滑らかに補間)
static uint8_t easeInOut8(uint8_t t) {
  if (t < 128) {
    return (uint8_t)(((uint16_t)t * t) >> 7);
  } else {
    uint8_t inv = 255 - t;
    return (uint8_t)(255 - (((uint16_t)inv * inv) >> 7));
  }
}

// 1色の中での明るさ包絡線 (0..63:フェードイン / 64..191:点灯 / 192..255:フェードアウト)
static uint8_t envelope8(uint8_t phase) {
  if (phase < 64) {
    return easeInOut8((uint8_t)(phase << 2));
  } else if (phase >= 192) {
    return easeInOut8((uint8_t)((255 - phase) << 2));
  }
  return 255;
}

// 滑らかなサイン波風のうねり (0 -> 255 -> 0)
static uint8_t smoothWave8(uint8_t x) {
  uint8_t tri = (x < 128) ? (uint8_t)(x << 1) : (uint8_t)((255 - x) << 1);
  return easeInOut8(tri);
}

// 簡易ガンマ補正 (gamma ≒ 2.0) 暗部の変化を滑らかにする
static uint8_t gammaCorrect(uint8_t v) {
  if (v == 0) return 0;
  return (uint8_t)(((uint16_t)v * v + 255) >> 8);
}

void setup() {
  strip.begin();
  strip.clear();
  strip.show();
}

void loop() {
  for (uint8_t i = 0; i < NUM_LEDS; i++) {
    // 端から端へわずかな位相差をつけて、全体が1つの色の波として滑らかに移り変わる
    uint16_t pos = masterStep + (uint16_t)(NUM_LEDS - 1 - i) * LED_PHASE_SHIFT;
    if (pos >= TOTAL_STEPS) {
      pos -= TOTAL_STEPS;
    }

    uint8_t colorIdx = (uint8_t)(pos >> 8);   // 0:緑, 1:赤, 2:白
    uint8_t phase    = (uint8_t)(pos & 0xFF); // その色の中での進行度 (0..255)

    // 色の切り替わり目は必ず明るさ0を通るため、隣り合う異色の衝突が起きない
    uint8_t env = envelope8(phase);

    // 同じ色の中をゆったり流れる光のうねりを重ねる
    uint8_t wave = smoothWave8((uint8_t)(wavePhase - (uint8_t)(i * WAVE_SPREAD)));
    uint8_t waveScale = WAVE_MIN + (uint8_t)(((uint16_t)(255 - WAVE_MIN) * wave) >> 8);

    uint8_t level  = (uint8_t)(((uint16_t)env * waveScale) >> 8);
    uint8_t gLevel = gammaCorrect(level);
    uint8_t bright = (uint8_t)(((uint16_t)gLevel * MAX_BRIGHTNESS + 127) >> 8);

    // 混色ゼロで純粋な 緑 / 赤 / 白 のみを出力
    if (colorIdx == 0) {
      strip.setPixelColor(i, 0, bright, 0);          // 緑 (モミの木)
    } else if (colorIdx == 1) {
      strip.setPixelColor(i, bright, 0, 0);          // 赤 (クリスマスレッド)
    } else {
      uint8_t w = (uint8_t)(((uint16_t)bright * WHITE_SCALE + 127) >> 8);
      strip.setPixelColor(i, w, w, w);               // 白 (スノーホワイト)
    }
  }

  strip.show();

  masterStep += COLOR_SPEED;
  if (masterStep >= TOTAL_STEPS) {
    masterStep -= TOTAL_STEPS;
  }
  wavePhase += WAVE_SPEED;

  delay(FRAME_DELAY_MS);
}
