#pragma once

#include <Arduino.h>
#include "Config.h"

// ============================================================================
//  Onboard CYD RGB LED Status Indicator (active-LOW on GPIO 4 / 16 / 17)
// ============================================================================

class StatusLed {
public:
  enum Mode : uint8_t {
    LED_OFF = 0,
    LED_SETUP_AP,     // Purple pulse
    LED_IDLE,         // Soft blue
    LED_PRINTING,     // Solid green
    LED_PREPARING,    // Cyan / yellow
    LED_PAUSED,       // Blinking yellow
    LED_FINISHED,     // Slow green blink
    LED_ERROR         // Fast red blink
  };

  void begin() {
    pinMode(CYD_LED_R, OUTPUT);
    pinMode(CYD_LED_G, OUTPUT);
    pinMode(CYD_LED_B, OUTPUT);
    writeRaw(false, false, false);
  }

  void setEnabled(bool en) {
    _enabled = en;
    if (!_enabled) writeRaw(false, false, false);
  }

  void setMode(Mode m) {
    _mode = m;
  }

  void update() {
    if (!_enabled || _mode == LED_OFF) {
      writeRaw(false, false, false);
      return;
    }

    unsigned long now = millis();
    switch (_mode) {
      case LED_SETUP_AP: {
        bool on = ((now / 600) % 2) == 0;
        writeRaw(on, false, on);
        break;
      }
      case LED_IDLE:
        writeRaw(false, false, true);
        break;
      case LED_PRINTING:
        writeRaw(false, true, false);
        break;
      case LED_PREPARING:
        writeRaw(false, true, true);
        break;
      case LED_PAUSED: {
        bool on = ((now / 700) % 2) == 0;
        writeRaw(on, on, false);
        break;
      }
      case LED_FINISHED: {
        bool on = ((now / 1200) % 2) == 0;
        writeRaw(false, on, false);
        break;
      }
      case LED_ERROR: {
        bool on = ((now / 300) % 2) == 0;
        writeRaw(on, false, false);
        break;
      }
      default:
        writeRaw(false, false, false);
        break;
    }
  }

private:
  bool _enabled = true;
  Mode _mode    = LED_OFF;

  static void writeRaw(bool r, bool g, bool b) {
    // CYD RGB LED is active-LOW
    digitalWrite(CYD_LED_R, r ? LOW : HIGH);
    digitalWrite(CYD_LED_G, g ? LOW : HIGH);
    digitalWrite(CYD_LED_B, b ? LOW : HIGH);
  }
};
