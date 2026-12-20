#include "UiManager.h"
#include "Storage.h"
#include <WiFi.h>
#include <time.h>

// ============================================================================
//  Color Palette (RGB565) — Bambu Lab Inspired Dark Theme
// ============================================================================
namespace Theme {
  static constexpr uint16_t BG          = 0x0882; // #0D1014 deep charcoal
  static constexpr uint16_t HEADER      = 0x10C3; // #141920 header bar
  static constexpr uint16_t CARD        = 0x1905; // #1A2029 card background
  static constexpr uint16_t CARD_DARK   = 0x10A3; // #12161D inset card
  static constexpr uint16_t BORDER      = 0x29A8; // #2B3442 subtle border
  static constexpr uint16_t TRACK       = 0x2167; // #242C38 gauge track

  static constexpr uint16_t BAMBU_GREEN = 0x0568; // #00AE42 Bambu green
  static constexpr uint16_t CYAN        = 0x2D5F; // #2EA8FF info / prepare
  static constexpr uint16_t AMBER       = 0xFD24; // #F5A623 paused / warning
  static constexpr uint16_t RED         = 0xEA28; // #EF4444 error / failed
  static constexpr uint16_t NOZZLE      = 0xFB46; // #FF6B35 hotend orange
  static constexpr uint16_t BED         = 0xFDE4; // #FBBF24 heatbed gold
  static constexpr uint16_t TEAL        = 0x16B4; // #14D4A0 finished
  static constexpr uint16_t SLATE       = 0x5AEF; // #5B6678 idle / muted badge

  static constexpr uint16_t TEXT        = 0xF7BF; // #F3F6FA crisp white
  static constexpr uint16_t MUTED       = 0x8CB4; // #8A95A5 secondary text
  static constexpr uint16_t DIM         = 0x52AA; // #525B68 dim text
}

static bool hitRect(uint16_t tx, uint16_t ty, int16_t x, int16_t y, int16_t w, int16_t h) {
  return (tx >= x && tx <= (x + w) && ty >= y && ty <= (y + h));
}

// ============================================================================
//  Public Lifecycle
// ============================================================================

void UiManager::begin(LGFX_CYD* tft, DeviceSettings* settings, BambuMqttManager* mqtt, StatusLed* led) {
  _tft      = tft;
  _settings = settings;
  _mqtt     = mqtt;
  _led      = led;
  memset(&_cachedState, 0, sizeof(_cachedState));

  _tft->init();
  applyDisplaySettings();
  _tft->fillScreen(Theme::BG);
}

void UiManager::applyDisplaySettings() {
  if (!_tft || !_settings) return;
  _tft->setRotation(_settings->rotation);
  _tft->invertDisplay(_settings->invertColors);
  _tft->setBrightness(_settings->brightness);
  if (_settings->touchCalValid) {
    _tft->setTouchCalibrate(_settings->touchCalData);
  }
  if (_led) {
    _led->setEnabled(_settings->rgbLedEnabled);
  }
}

void UiManager::setScreen(UiScreen screen) {
  if (_screen != screen) {
    _screen           = screen;
    _fullRedraw       = true;
    _confirmWifiReset = false;
    if (_mqtt) {
      _mqtt->setFleetMode(screen == SCREEN_FLEET);
    }
  }
}

bool UiManager::consumeWifiResetRequest() {
  if (_wifiResetReq) {
    _wifiResetReq = false;
    return true;
  }
  return false;
}

void UiManager::showBootSplash(const char* statusLine) {
  _tft->startWrite();
  _tft->fillScreen(Theme::BG);

  // Stylized Bambu-inspired green emblem
  _tft->fillRoundRect(136, 44, 20, 48, 4, Theme::BAMBU_GREEN);
  _tft->fillRoundRect(164, 44, 20, 48, 4, Theme::BAMBU_GREEN);
  _tft->fillRect(136, 62, 20, 6, Theme::BG);
  _tft->fillRect(164, 70, 20, 6, Theme::BG);

  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font4);
  _tft->setTextColor(Theme::TEXT, Theme::BG);
  _tft->drawString("Bambu Monitor", 160, 120);

  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::BAMBU_GREEN, Theme::BG);
  _tft->drawString("ESP32 CYD  v" APP_VERSION, 160, 146);

  _tft->fillRoundRect(30, 174, 260, 32, 6, Theme::CARD);
  _tft->drawRoundRect(30, 174, 260, 32, 6, Theme::BORDER);
  _tft->setTextColor(Theme::MUTED, Theme::CARD);
  _tft->drawString(statusLine, 160, 190);
  _tft->endWrite();
}

// ============================================================================
//  Main UI Loop
// ============================================================================

void UiManager::update(bool wifiConnected, bool apMode, const String& ipStr) {
  handleTouch(wifiConnected, apMode, ipStr);

  // Auto-cycle printers in Detail screen when enabled
  if (_screen == SCREEN_DETAIL && _settings->autoCycle && _settings->printerCount > 1) {
    unsigned long now = millis();
    if (_lastCycleMs == 0) _lastCycleMs = now;
    if (now - _lastCycleMs >= (unsigned long)_settings->cycleSeconds * 1000UL) {
      _lastCycleMs = now;
      selectNextPrinter(1);
    }
  }

  updateStatusLed(apMode);

  uint32_t mqttCnt = _mqtt ? _mqtt->getUpdateCounter() : 0;
  unsigned long now = millis();
  bool periodicTick = (now - _lastPeriodicMs >= 1000);
  bool mqttChanged  = (mqttCnt != _lastMqttCounter);

  if (!_fullRedraw && !mqttChanged && !periodicTick) {
    return;
  }

  if (periodicTick) _lastPeriodicMs = now;
  _lastMqttCounter = mqttCnt;

  switch (_screen) {
    case SCREEN_SETUP_AP:
      if (_fullRedraw) {
        drawSetupApScreen(ipStr);
        _fullRedraw = false;
      }
      break;

    case SCREEN_NO_PRINTERS:
      if (_fullRedraw) {
        drawNoPrintersScreen(ipStr);
        _fullRedraw = false;
      }
      break;

    case SCREEN_DETAIL:
      drawDetailScreen(_fullRedraw);
      _fullRedraw = false;
      break;

    case SCREEN_FLEET:
      drawFleetScreen(_fullRedraw);
      _fullRedraw = false;
      break;

    case SCREEN_SETTINGS:
      if (_fullRedraw) {
        drawSettingsScreen(ipStr);
        _fullRedraw = false;
      }
      break;

    default:
      break;
  }
}

// ============================================================================
//  Touch Handling
// ============================================================================

void UiManager::handleTouch(bool wifiConnected, bool apMode, const String& ipStr) {
  uint16_t tx = 0, ty = 0;
  if (!_tft->getTouch(&tx, &ty)) return;

  unsigned long now = millis();
  if (now - _lastTouchMs < 260) return; // Clean debounce
  _lastTouchMs = now;

  Serial.printf("[TOUCH] screen=%u x=%u y=%u\n", (uint8_t)_screen, tx, ty);

  switch (_screen) {
    case SCREEN_DETAIL:
      handleDetailTouch(tx, ty);
      break;
    case SCREEN_FLEET:
      handleFleetTouch(tx, ty);
      break;
    case SCREEN_SETTINGS:
      handleSettingsTouch(tx, ty);
      break;
    case SCREEN_SETUP_AP:
    case SCREEN_NO_PRINTERS:
      handleSetupTouch(tx, ty);
      break;
    default:
      break;
  }
  (void)wifiConnected;
  (void)apMode;
  (void)ipStr;
}

void UiManager::handleDetailTouch(uint16_t x, uint16_t y) {
  // Top header: Grid button (246..281) & Gear button (282..319)
  if (hitRect(x, y, 244, 0, 38, 34)) {
    setScreen(SCREEN_FLEET);
    return;
  }
  if (hitRect(x, y, 282, 0, 38, 34)) {
    setScreen(SCREEN_SETTINGS);
    return;
  }

  // Bottom switcher bar (y = 208..240)
  if (y >= 208) {
    if (x < 46) {
      _lastCycleMs = millis();
      selectNextPrinter(-1);
      return;
    }
    if (x > 274) {
      _lastCycleMs = millis();
      selectNextPrinter(1);
      return;
    }

    // Direct printer pill tap
    uint8_t enabledIdx[MAX_PRINTERS];
    uint8_t enabledCount = 0;
    for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
      if (_settings->printers[i].enabled) enabledIdx[enabledCount++] = i;
    }
    if (enabledCount > 0) {
      int16_t barW = 228;
      int16_t slotW = barW / enabledCount;
      int16_t relX = (int16_t)x - 46;
      if (relX >= 0 && slotW > 0) {
        int slot = relX / slotW;
        if (slot >= 0 && slot < enabledCount) {
          _lastCycleMs = millis();
          _mqtt->setActivePrinter(enabledIdx[slot]);
          _fullRedraw = true;
        }
      }
    }
  }
}

void UiManager::handleFleetTouch(uint16_t x, uint16_t y) {
  // Header buttons
  if (hitRect(x, y, 244, 0, 38, 34)) {
    setScreen(SCREEN_DETAIL);
    return;
  }
  if (hitRect(x, y, 282, 0, 38, 34)) {
    setScreen(SCREEN_SETTINGS);
    return;
  }

  // Collect enabled printers
  uint8_t enabledIdx[MAX_PRINTERS];
  uint8_t enabledCount = 0;
  for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
    if (_settings->printers[i].enabled) enabledIdx[enabledCount++] = i;
  }

  // 2x2 printer cards (y = 38..206)
  for (uint8_t slot = 0; slot < 4; slot++) {
    uint8_t listIdx = _fleetPage * 4 + slot;
    if (listIdx >= enabledCount) break;
    int16_t cx = (slot % 2 == 0) ? 8 : 164;
    int16_t cy = (slot < 2) ? 38 : 125;
    if (hitRect(x, y, cx, cy, 148, 81)) {
      _mqtt->setActivePrinter(enabledIdx[listIdx]);
      setScreen(SCREEN_DETAIL);
      return;
    }
  }

  // Bottom bar: page toggle & auto-cycle toggle
  if (y >= 208) {
    if (x < 155 && enabledCount > 4) {
      _fleetPage = (_fleetPage == 0) ? 1 : 0;
      _fullRedraw = true;
    } else if (x >= 165) {
      _settings->autoCycle = !_settings->autoCycle;
      Storage::saveDisplaySettings(*_settings);
      _fullRedraw = true;
    }
  }
}

void UiManager::handleSettingsTouch(uint16_t x, uint16_t y) {
  // Back button (top-left)
  if (hitRect(x, y, 0, 0, 90, 34)) {
    if (_settings->printerCount > 0) setScreen(SCREEN_DETAIL);
    else setScreen(SCREEN_NO_PRINTERS);
    return;
  }

  // Row 1 (y = 40..84): Brightness | Invert Colors
  if (hitRect(x, y, 10, 40, 145, 44)) {
    if (_settings->brightness < 90)       _settings->brightness = 140;
    else if (_settings->brightness < 180) _settings->brightness = 205;
    else if (_settings->brightness < 240) _settings->brightness = 255;
    else                                  _settings->brightness = 65;
    applyDisplaySettings();
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
    return;
  }
  if (hitRect(x, y, 165, 40, 145, 44)) {
    _settings->invertColors = !_settings->invertColors;
    applyDisplaySettings();
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
    return;
  }

  // Row 2 (y = 92..136): Flip 180 | RGB LED
  if (hitRect(x, y, 10, 92, 145, 44)) {
    _settings->rotation = (_settings->rotation == 1) ? 3 : 1;
    applyDisplaySettings();
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
    return;
  }
  if (hitRect(x, y, 165, 92, 145, 44)) {
    _settings->rgbLedEnabled = !_settings->rgbLedEnabled;
    applyDisplaySettings();
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
    return;
  }

  // Row 3 (y = 144..188): Auto-Cycle | Touch Calibrate
  if (hitRect(x, y, 10, 144, 145, 44)) {
    _settings->autoCycle = !_settings->autoCycle;
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
    return;
  }
  if (hitRect(x, y, 165, 144, 145, 44)) {
    runTouchCalibration();
    _fullRedraw = true;
    return;
  }

  // Bottom right: WiFi Reset button (x = 212..312, y = 196..234)
  if (hitRect(x, y, 210, 196, 104, 40)) {
    if (!_confirmWifiReset) {
      _confirmWifiReset = true;
      _fullRedraw = true;
    } else {
      _wifiResetReq = true;
      _confirmWifiReset = false;
    }
  }
}

void UiManager::handleSetupTouch(uint16_t x, uint16_t y) {
  // Quick display buttons at bottom of Setup / No-Printers screens
  if (hitRect(x, y, 10, 200, 95, 32)) {
    _settings->invertColors = !_settings->invertColors;
    applyDisplaySettings();
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
  } else if (hitRect(x, y, 112, 200, 95, 32)) {
    _settings->rotation = (_settings->rotation == 1) ? 3 : 1;
    applyDisplaySettings();
    Storage::saveDisplaySettings(*_settings);
    _fullRedraw = true;
  } else if (hitRect(x, y, 214, 200, 96, 32)) {
    if (_screen == SCREEN_NO_PRINTERS) {
      setScreen(SCREEN_SETTINGS);
    } else {
      runTouchCalibration();
      _fullRedraw = true;
    }
  }
}

// ============================================================================
//  Screen Drawing: Setup AP & No Printers
// ============================================================================

void UiManager::drawSetupApScreen(const String& ipStr) {
  _tft->startWrite();
  _tft->fillScreen(Theme::BG);
  drawHeader("WiFi Setup Mode", "AP MODE", Theme::CYAN, false, false);

  _tft->fillRoundRect(10, 42, 300, 148, 8, Theme::CARD);
  _tft->drawRoundRect(10, 42, 300, 148, 8, Theme::BORDER);

  _tft->setTextDatum(TL_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::BAMBU_GREEN, Theme::CARD);
  _tft->drawString("1. Join WiFi network on phone/PC:", 22, 54);

  _tft->setFont(&fonts::Font4);
  _tft->setTextColor(Theme::TEXT, Theme::CARD);
  _tft->drawString(AP_SSID, 22, 76);

  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::BAMBU_GREEN, Theme::CARD);
  _tft->drawString("2. Open browser (captive portal):", 22, 112);

  _tft->setFont(&fonts::Font4);
  _tft->setTextColor(Theme::CYAN, Theme::CARD);
  String url = "http://" + (ipStr.length() ? ipStr : String("192.168.4.1"));
  _tft->drawString(url, 22, 134);

  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::MUTED, Theme::CARD);
  _tft->drawString("Add WiFi + Bambu printer IPs & Access Codes", 22, 166);

  // Quick hardware buttons
  auto drawBtn = [&](int16_t bx, const char* label) {
    _tft->fillRoundRect(bx, 200, 96, 32, 6, Theme::CARD);
    _tft->drawRoundRect(bx, 200, 96, 32, 6, Theme::BORDER);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::TEXT, Theme::CARD);
    _tft->drawString(label, bx + 48, 216);
  };
  drawBtn(10,  "Invert RGB");
  drawBtn(112, "Flip 180");
  drawBtn(214, "Cal Touch");
  _tft->endWrite();
}

void UiManager::drawNoPrintersScreen(const String& ipStr) {
  _tft->startWrite();
  _tft->fillScreen(Theme::BG);
  drawHeader("Bambu Monitor", "ONLINE", Theme::BAMBU_GREEN, false, false);

  _tft->fillRoundRect(10, 42, 300, 148, 8, Theme::CARD);
  _tft->drawRoundRect(10, 42, 300, 148, 8, Theme::BORDER);

  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font4);
  _tft->setTextColor(Theme::TEXT, Theme::CARD);
  _tft->drawString("No Printers Added Yet", 160, 68);

  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::MUTED, Theme::CARD);
  _tft->drawString("Open the Web Dashboard to add up to 6 printers:", 160, 98);

  _tft->setFont(&fonts::Font4);
  _tft->setTextColor(Theme::BAMBU_GREEN, Theme::CARD);
  _tft->drawString("http://" + ipStr, 160, 132);

  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::CYAN, Theme::CARD);
  _tft->drawString("or http://" MDNS_HOST ".local", 160, 164);

  auto drawBtn = [&](int16_t bx, const char* label) {
    _tft->fillRoundRect(bx, 200, 96, 32, 6, Theme::CARD);
    _tft->drawRoundRect(bx, 200, 96, 32, 6, Theme::BORDER);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::TEXT, Theme::CARD);
    _tft->drawString(label, bx + 48, 216);
  };
  drawBtn(10,  "Invert RGB");
  drawBtn(112, "Flip 180");
  drawBtn(214, "Settings");
  _tft->endWrite();
}

// ============================================================================
//  Screen Drawing: Detail Dashboard (320x240)
// ============================================================================

void UiManager::drawHeader(const char* title, const char* badgeText, uint16_t badgeColor, bool showGridBtn, bool showGearBtn) {
  _tft->fillRect(0, 0, 320, 32, Theme::HEADER);
  _tft->drawFastHLine(0, 32, 320, Theme::BORDER);

  // WiFi indicator dot
  bool wifiOk = (WiFi.status() == WL_CONNECTED);
  _tft->fillCircle(12, 16, 4, wifiOk ? Theme::BAMBU_GREEN : Theme::AMBER);

  // Title
  _tft->setTextDatum(ML_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::TEXT, Theme::HEADER);
  char shortTitle[20];
  strlcpy(shortTitle, title, sizeof(shortTitle));
  _tft->drawString(shortTitle, 22, 16);

  // Status pill
  int16_t pillX = (showGridBtn || showGearBtn) ? 164 : 232;
  int16_t pillW = 76;
  _tft->fillRoundRect(pillX, 6, pillW, 20, 5, badgeColor);
  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::BG, badgeColor);
  _tft->drawString(badgeText, pillX + pillW / 2, 16);

  // Fleet Grid icon button
  if (showGridBtn) {
    _tft->fillRoundRect(247, 4, 30, 24, 5, Theme::CARD);
    _tft->drawRoundRect(247, 4, 30, 24, 5, Theme::BORDER);
    _tft->fillRect(254, 9,  6, 6, Theme::TEXT);
    _tft->fillRect(263, 9,  6, 6, Theme::TEXT);
    _tft->fillRect(254, 17, 6, 6, Theme::TEXT);
    _tft->fillRect(263, 17, 6, 6, Theme::TEXT);
  }

  // Settings Gear icon button
  if (showGearBtn) {
    _tft->fillRoundRect(283, 4, 30, 24, 5, Theme::CARD);
    _tft->drawRoundRect(283, 4, 30, 24, 5, Theme::BORDER);
    _tft->drawCircle(298, 16, 6, Theme::TEXT);
    _tft->drawCircle(298, 16, 5, Theme::TEXT);
    _tft->fillCircle(298, 16, 2, Theme::TEXT);
    _tft->fillRect(297, 8,  2, 3, Theme::TEXT);
    _tft->fillRect(297, 21, 2, 3, Theme::TEXT);
    _tft->fillRect(290, 15, 3, 2, Theme::TEXT);
    _tft->fillRect(303, 15, 3, 2, Theme::TEXT);
  }
}

void UiManager::drawDetailScreen(bool full) {
  int8_t idx = _mqtt ? _mqtt->getActivePrinter() : 0;
  if (idx < 0 || idx >= _settings->printerCount) {
    setScreen(SCREEN_NO_PRINTERS);
    return;
  }

  PrinterState st;
  _mqtt->getPrinterState(idx, st);
  const PrinterConfig& cfg = _settings->printers[idx];

  bool printerSwitched = (idx != _lastDrawnPrinter);
  if (printerSwitched) full = true;

  _tft->startWrite();
  if (full) {
    _tft->fillScreen(Theme::BG);
  }

  // Header
  bool headerChanged = full ||
    strcmp(st.gcodeState, _cachedState.gcodeState) != 0 ||
    st.connected != _cachedState.connected ||
    st.printError != _cachedState.printError;
  if (headerChanged) {
    const char* name = cfg.name[0] ? cfg.name : cfg.serial;
    drawHeader(name, stateLabel(st), stateColor(st), true, true);
  }

  // Job / Stage strip
  bool jobChanged = full ||
    strcmp(st.subtaskName, _cachedState.subtaskName) != 0 ||
    st.layerNum != _cachedState.layerNum ||
    st.totalLayers != _cachedState.totalLayers ||
    st.stageCode != _cachedState.stageCode ||
    st.speedLevel != _cachedState.speedLevel ||
    st.connected != _cachedState.connected ||
    strcmp(st.lastError, _cachedState.lastError) != 0;
  if (jobChanged) {
    drawDetailJobStrip(st);
  }

  // Progress Ring card
  bool progChanged = full ||
    st.progressPct != _cachedState.progressPct ||
    st.remainingMin != _cachedState.remainingMin ||
    st.connected != _cachedState.connected ||
    strcmp(st.gcodeState, _cachedState.gcodeState) != 0;
  if (progChanged) {
    drawDetailProgressCard(st);
  }

  // Temperature / Fan cards
  bool tempChanged = full ||
    (int)roundf(st.nozzleTemp) != (int)roundf(_cachedState.nozzleTemp) ||
    (int)roundf(st.nozzleTarget) != (int)roundf(_cachedState.nozzleTarget) ||
    (int)roundf(st.bedTemp) != (int)roundf(_cachedState.bedTemp) ||
    (int)roundf(st.bedTarget) != (int)roundf(_cachedState.bedTarget) ||
    (int)roundf(st.chamberTemp) != (int)roundf(_cachedState.chamberTemp) ||
    st.partFanPct != _cachedState.partFanPct ||
    st.auxFanPct != _cachedState.auxFanPct ||
    st.speedLevel != _cachedState.speedLevel;
  if (tempChanged) {
    drawDetailTempCards(st);
  }

  // AMS Filament strip (redraw on full or AMS/error change)
  bool amsChanged = full ||
    st.hasAms != _cachedState.hasAms ||
    st.activeTray != _cachedState.activeTray ||
    st.amsHumidity != _cachedState.amsHumidity ||
    st.printError != _cachedState.printError ||
    memcmp(st.trays, _cachedState.trays, sizeof(st.trays)) != 0;
  if (amsChanged) {
    drawDetailAmsStrip(cfg, st);
  }

  // Bottom printer switcher bar
  if (full) {
    drawDetailBottomBar();
  }

  _tft->endWrite();
  _cachedState      = st;
  _lastDrawnPrinter = idx;
}

void UiManager::drawDetailJobStrip(const PrinterState& st) {
  _tft->fillRect(0, 34, 320, 29, Theme::BG);
  _tft->setTextDatum(TL_DATUM);
  _tft->setFont(&fonts::Font2);

  // Line 1: Job / Model name
  char jobBuf[36];
  if (!st.connected && !st.hasData) {
    snprintf(jobBuf, sizeof(jobBuf), "Connecting to printer...");
    _tft->setTextColor(Theme::AMBER, Theme::BG);
  } else if (st.subtaskName[0] != '\0' && strcmp(st.gcodeState, "IDLE") != 0) {
    strlcpy(jobBuf, st.subtaskName, sizeof(jobBuf));
    _tft->setTextColor(Theme::TEXT, Theme::BG);
  } else {
    snprintf(jobBuf, sizeof(jobBuf), "Printer Idle - Ready");
    _tft->setTextColor(Theme::MUTED, Theme::BG);
  }
  _tft->drawString(jobBuf, 10, 35);

  // Line 2: Layer info (left) + Stage or Speed (right)
  char leftInfo[28];
  if (st.totalLayers > 0) {
    snprintf(leftInfo, sizeof(leftInfo), "Layer %u / %u", st.layerNum, st.totalLayers);
  } else if (!st.connected && st.lastError[0]) {
    snprintf(leftInfo, sizeof(leftInfo), "%s", st.lastError);
  } else {
    snprintf(leftInfo, sizeof(leftInfo), "Local MQTT :8883");
  }
  _tft->setTextColor(Theme::MUTED, Theme::BG);
  _tft->drawString(leftInfo, 10, 50);

  const char* stage = bambuStageName(st.stageCode);
  char rightInfo[24];
  if (stage[0] != '\0' && st.stageCode != 0) {
    strlcpy(rightInfo, stage, sizeof(rightInfo));
    _tft->setTextColor(Theme::CYAN, Theme::BG);
  } else if (st.speedLevel >= 1 && st.speedLevel <= 4 && strcmp(st.gcodeState, "RUNNING") == 0) {
    snprintf(rightInfo, sizeof(rightInfo), "SPD: %s", bambuSpeedName(st.speedLevel));
    _tft->setTextColor(st.speedLevel >= 3 ? Theme::AMBER : Theme::BAMBU_GREEN, Theme::BG);
  } else {
    rightInfo[0] = '\0';
  }

  if (rightInfo[0] != '\0') {
    _tft->setTextDatum(TR_DATUM);
    _tft->drawString(rightInfo, 310, 50);
  }
}

void UiManager::drawDetailProgressCard(const PrinterState& st) {
  const int16_t x = 8, y = 66, w = 138, h = 108;
  _tft->fillRoundRect(x, y, w, h, 8, Theme::CARD);
  _tft->drawRoundRect(x, y, w, h, 8, Theme::BORDER);

  const int16_t cx = x + w / 2;
  const int16_t cy = y + 46;
  const int16_t rOut = 38;
  const int16_t rIn  = 29;

  uint16_t ringCol = stateColor(st);

  // Full background track ring
  _tft->fillArc(cx, cy, rOut, rIn, 0, 360, Theme::TRACK);

  // Progress arc starting from 12 o'clock (270 deg in LovyanGFX angle space)
  uint8_t pct = st.progressPct;
  if (pct > 0) {
    float sweep = (pct / 100.0f) * 360.0f;
    float startA = 270.0f;
    float endA   = startA + sweep;
    if (endA <= 360.0f) {
      _tft->fillArc(cx, cy, rOut, rIn, startA, endA, ringCol);
    } else {
      _tft->fillArc(cx, cy, rOut, rIn, startA, 360.0f, ringCol);
      _tft->fillArc(cx, cy, rOut, rIn, 0.0f, endA - 360.0f, ringCol);
    }
  }

  // Percentage number inside ring
  char pctBuf[8];
  snprintf(pctBuf, sizeof(pctBuf), "%u%%", pct);
  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font4);
  _tft->setTextColor(Theme::TEXT, Theme::CARD);
  _tft->drawString(pctBuf, cx, cy + 1);

  // Remaining time & ETA along bottom of card
  char remBuf[16];
  char etaBuf[12];
  char footer[32];
  if (st.remainingMin > 0) {
    formatDuration(st.remainingMin, remBuf, sizeof(remBuf));
    formatEta(st.remainingMin, etaBuf, sizeof(etaBuf));
    if (etaBuf[0] != '\0') {
      snprintf(footer, sizeof(footer), "%s  %s", remBuf, etaBuf);
    } else {
      snprintf(footer, sizeof(footer), "%s left", remBuf);
    }
  } else if (strcmp(st.gcodeState, "FINISH") == 0) {
    snprintf(footer, sizeof(footer), "Print Complete!");
  } else {
    snprintf(footer, sizeof(footer), "--:--");
  }

  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(st.remainingMin > 0 ? Theme::TEXT : Theme::MUTED, Theme::CARD);
  _tft->drawString(footer, cx, y + h - 12);
}

void UiManager::drawDetailTempCards(const PrinterState& st) {
  const int16_t x = 152, w = 160;

  // --- Card 1: Nozzle Temp (y = 66..99) ---
  {
    const int16_t y = 66, h = 33;
    _tft->fillRoundRect(x, y, w, h, 7, Theme::CARD);
    _tft->drawRoundRect(x, y, w, h, 7, Theme::BORDER);

    _tft->fillRoundRect(x + 6, y + 6, 36, 20, 4, Theme::NOZZLE);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::BG, Theme::NOZZLE);
    _tft->drawString("NOZ", x + 24, y + 16);

    char val[24];
    snprintf(val, sizeof(val), "%d/%d C", (int)roundf(st.nozzleTemp), (int)roundf(st.nozzleTarget));
    _tft->setTextDatum(MR_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::TEXT, Theme::CARD);
    _tft->drawString(val, x + w - 8, y + 15);

    // Mini heat progress bar
    if (st.nozzleTarget > 10.0f) {
      float ratio = constrain(st.nozzleTemp / st.nozzleTarget, 0.0f, 1.0f);
      _tft->fillRect(x + 8, y + h - 4, (int16_t)((w - 16) * ratio), 2, Theme::NOZZLE);
    }
  }

  // --- Card 2: Bed Temp (y = 103..136) ---
  {
    const int16_t y = 103, h = 33;
    _tft->fillRoundRect(x, y, w, h, 7, Theme::CARD);
    _tft->drawRoundRect(x, y, w, h, 7, Theme::BORDER);

    _tft->fillRoundRect(x + 6, y + 6, 36, 20, 4, Theme::BED);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::BG, Theme::BED);
    _tft->drawString("BED", x + 24, y + 16);

    char val[24];
    snprintf(val, sizeof(val), "%d/%d C", (int)roundf(st.bedTemp), (int)roundf(st.bedTarget));
    _tft->setTextDatum(MR_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::TEXT, Theme::CARD);
    _tft->drawString(val, x + w - 8, y + 15);

    if (st.bedTarget > 10.0f) {
      float ratio = constrain(st.bedTemp / st.bedTarget, 0.0f, 1.0f);
      _tft->fillRect(x + 8, y + h - 4, (int16_t)((w - 16) * ratio), 2, Theme::BED);
    }
  }

  // --- Card 3: Fans & Chamber (y = 140..174) ---
  {
    const int16_t y = 140, h = 34;
    _tft->fillRoundRect(x, y, w, h, 7, Theme::CARD);
    _tft->drawRoundRect(x, y, w, h, 7, Theme::BORDER);

    _tft->setFont(&fonts::Font2);
    _tft->setTextDatum(ML_DATUM);
    char fanStr[24];
    snprintf(fanStr, sizeof(fanStr), "FAN %u%%", st.partFanPct);
    _tft->setTextColor(Theme::CYAN, Theme::CARD);
    _tft->drawString(fanStr, x + 8, y + 17);

    _tft->setTextDatum(MR_DATUM);
    char rightStr[24];
    if (st.hasChamberTemp) {
      snprintf(rightStr, sizeof(rightStr), "CHM %dC", (int)roundf(st.chamberTemp));
      _tft->setTextColor(Theme::MUTED, Theme::CARD);
    } else {
      snprintf(rightStr, sizeof(rightStr), "AUX %u%%", st.auxFanPct);
      _tft->setTextColor(Theme::MUTED, Theme::CARD);
    }
    _tft->drawString(rightStr, x + w - 8, y + 17);
  }
}

void UiManager::drawDetailAmsStrip(const PrinterConfig& cfg, const PrinterState& st) {
  const int16_t x = 8, y = 179, w = 304, h = 28;
  _tft->fillRoundRect(x, y, w, h, 6, Theme::CARD_DARK);
  _tft->drawRoundRect(x, y, w, h, 6, Theme::BORDER);

  // Priority alert if printer reported a hardware/print error code
  if (st.printError != 0) {
    _tft->fillRoundRect(x, y, w, h, 6, Theme::RED);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    char errStr[40];
    snprintf(errStr, sizeof(errStr), "ALERT: Printer Error 0x%08X", (unsigned int)st.printError);
    _tft->setTextColor(Theme::TEXT, Theme::RED);
    _tft->drawString(errStr, x + w / 2, y + h / 2);
    return;
  }

  if (st.hasAms) {
    // 4 AMS filament slot pills + humidity badge
    const int16_t slotW = 62;
    const int16_t gap   = 4;
    int activeLocal = (st.activeTray >= 0 && st.activeTray < 16) ? (st.activeTray % 4) : -1;

    for (int t = 0; t < MAX_AMS_TRAYS; t++) {
      int16_t sx = x + 4 + t * (slotW + gap);
      int16_t sy = y + 3;
      int16_t sh = h - 6;
      bool isAct = (t == activeLocal);

      _tft->fillRoundRect(sx, sy, slotW, sh, 4, Theme::CARD);
      _tft->drawRoundRect(sx, sy, slotW, sh, 4, isAct ? Theme::BAMBU_GREEN : Theme::BORDER);

      if (st.trays[t].present) {
        uint16_t col565 = rgb888To565(st.trays[t].colorRgb);
        _tft->fillCircle(sx + 10, sy + sh / 2, 5, col565);
        _tft->drawCircle(sx + 10, sy + sh / 2, 5, Theme::BORDER);

        _tft->setTextDatum(ML_DATUM);
        _tft->setFont(&fonts::Font2);
        _tft->setTextColor(isAct ? Theme::TEXT : Theme::MUTED, Theme::CARD);
        char mat[6];
        strlcpy(mat, st.trays[t].type, sizeof(mat));
        _tft->drawString(mat, sx + 18, sy + sh / 2);
      } else {
        _tft->setTextDatum(MC_DATUM);
        _tft->setFont(&fonts::Font2);
        _tft->setTextColor(Theme::DIM, Theme::CARD);
        _tft->drawString("--", sx + slotW / 2, sy + sh / 2);
      }
    }

    // AMS Humidity indicator (rightmost box)
    int16_t hx = x + 4 + 4 * (slotW + gap);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    char hum[10];
    if (st.amsHumidity >= 0) snprintf(hum, sizeof(hum), "H:%d", st.amsHumidity);
    else snprintf(hum, sizeof(hum), "AMS");
    _tft->setTextColor(Theme::CYAN, Theme::CARD_DARK);
    _tft->drawString(hum, hx + 16, y + h / 2);
  } else {
    // Non-AMS info bar
    _tft->setTextDatum(ML_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::MUTED, Theme::CARD_DARK);
    char info[44];
    snprintf(info, sizeof(info), "External Spool | %s", cfg.ip);
    _tft->drawString(info, x + 10, y + h / 2);
  }
}

void UiManager::drawDetailBottomBar() {
  _tft->fillRect(0, 211, 320, 29, Theme::HEADER);
  _tft->drawFastHLine(0, 211, 320, Theme::BORDER);

  // Left & Right switch arrows
  _tft->fillRoundRect(4, 214, 38, 22, 5, Theme::CARD);
  _tft->drawRoundRect(4, 214, 38, 22, 5, Theme::BORDER);
  _tft->fillRoundRect(278, 214, 38, 22, 5, Theme::CARD);
  _tft->drawRoundRect(278, 214, 38, 22, 5, Theme::BORDER);

  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::TEXT, Theme::CARD);
  _tft->drawString("<", 23, 225);
  _tft->drawString(">", 297, 225);

  // Printer tabs in center (x = 46..274)
  uint8_t enabledIdx[MAX_PRINTERS];
  uint8_t enabledCount = 0;
  for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
    if (_settings->printers[i].enabled) enabledIdx[enabledCount++] = i;
  }

  if (enabledCount == 0) return;

  int8_t active = _mqtt ? _mqtt->getActivePrinter() : 0;
  int16_t areaX = 46;
  int16_t areaW = 228;
  int16_t gap   = 4;
  int16_t tabW  = (areaW - gap * (enabledCount - 1)) / enabledCount;

  for (uint8_t i = 0; i < enabledCount; i++) {
    uint8_t pIdx = enabledIdx[i];
    bool isSel   = (pIdx == active);
    int16_t tx   = areaX + i * (tabW + gap);

    uint16_t bg = isSel ? Theme::BAMBU_GREEN : Theme::CARD;
    uint16_t fg = isSel ? Theme::BG : Theme::MUTED;
    _tft->fillRoundRect(tx, 214, tabW, 22, 5, bg);
    if (!isSel) _tft->drawRoundRect(tx, 214, tabW, 22, 5, Theme::BORDER);

    // Fit short label based on number of printers
    char lbl[16];
    if (enabledCount <= 2) {
      strlcpy(lbl, _settings->printers[pIdx].name, 12);
    } else if (enabledCount <= 4) {
      strlcpy(lbl, _settings->printers[pIdx].name, 7);
    } else {
      snprintf(lbl, sizeof(lbl), "P%u", pIdx + 1);
    }
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(fg, bg);
    _tft->drawString(lbl, tx + tabW / 2, 225);
  }
}

// ============================================================================
//  Screen Drawing: Fleet Overview Grid (2x2)
// ============================================================================

void UiManager::drawFleetScreen(bool full) {
  uint8_t enabledIdx[MAX_PRINTERS];
  uint8_t enabledCount = 0;
  for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
    if (_settings->printers[i].enabled) enabledIdx[enabledCount++] = i;
  }

  _tft->startWrite();
  if (full) {
    _tft->fillScreen(Theme::BG);
    char hdr[24];
    snprintf(hdr, sizeof(hdr), "Printer Fleet (%u)", enabledCount);
    drawHeader(hdr, "FLEET", Theme::CYAN, true, true);
  }

  int8_t pollingIdx = _mqtt ? _mqtt->getConnectedIndex() : -1;

  for (uint8_t slot = 0; slot < 4; slot++) {
    int16_t cx = (slot % 2 == 0) ? 8 : 164;
    int16_t cy = (slot < 2) ? 38 : 125;
    int16_t cw = 148;
    int16_t ch = 81;

    uint8_t listIdx = _fleetPage * 4 + slot;
    if (listIdx >= enabledCount) {
      if (full) {
        _tft->fillRoundRect(cx, cy, cw, ch, 7, Theme::CARD_DARK);
        _tft->drawRoundRect(cx, cy, cw, ch, 7, Theme::BORDER);
        _tft->setTextDatum(MC_DATUM);
        _tft->setFont(&fonts::Font2);
        _tft->setTextColor(Theme::DIM, Theme::CARD_DARK);
        _tft->drawString("Empty Slot", cx + cw / 2, cy + ch / 2);
      }
      continue;
    }

    uint8_t pIdx = enabledIdx[listIdx];
    const PrinterConfig& cfg = _settings->printers[pIdx];
    PrinterState st;
    _mqtt->getPrinterState(pIdx, st);
    uint16_t col = stateColor(st);

    _tft->fillRoundRect(cx, cy, cw, ch, 7, Theme::CARD);
    _tft->drawRoundRect(cx, cy, cw, ch, 7, (pIdx == pollingIdx) ? Theme::CYAN : Theme::BORDER);
    // Top accent bar
    _tft->fillRoundRect(cx + 2, cy + 2, cw - 4, 4, 2, col);

    // Printer name
    _tft->setTextDatum(TL_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::TEXT, Theme::CARD);
    char nm[14];
    strlcpy(nm, cfg.name[0] ? cfg.name : cfg.serial, sizeof(nm));
    _tft->drawString(nm, cx + 7, cy + 10);

    // Status text (top-right)
    _tft->setTextDatum(TR_DATUM);
    _tft->setTextColor(col, Theme::CARD);
    _tft->drawString(stateLabel(st), cx + cw - 7, cy + 10);

    // Progress bar
    int16_t bx = cx + 7, by = cy + 32, bw = cw - 14, bh = 10;
    _tft->fillRoundRect(bx, by, bw, bh, 3, Theme::TRACK);
    if (st.progressPct > 0) {
      int16_t fillW = (bw * st.progressPct) / 100;
      if (fillW < 4) fillW = 4;
      _tft->fillRoundRect(bx, by, fillW, bh, 3, col);
    }

    // % & remaining time
    char pctRem[24];
    if (st.remainingMin > 0) {
      char dur[12];
      formatDuration(st.remainingMin, dur, sizeof(dur));
      snprintf(pctRem, sizeof(pctRem), "%u%% | %s", st.progressPct, dur);
    } else {
      snprintf(pctRem, sizeof(pctRem), "%u%%", st.progressPct);
    }
    _tft->setTextDatum(TL_DATUM);
    _tft->setTextColor(Theme::TEXT, Theme::CARD);
    _tft->drawString(pctRem, cx + 7, cy + 46);

    // Mini temps
    char temps[24];
    snprintf(temps, sizeof(temps), "N:%dC  B:%dC", (int)roundf(st.nozzleTemp), (int)roundf(st.bedTemp));
    _tft->setTextColor(Theme::MUTED, Theme::CARD);
    _tft->drawString(temps, cx + 7, cy + 63);
  }

  // Bottom bar
  _tft->fillRect(0, 211, 320, 29, Theme::HEADER);
  _tft->drawFastHLine(0, 211, 320, Theme::BORDER);
  _tft->setTextDatum(ML_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::MUTED, Theme::HEADER);
  if (enabledCount > 4) {
    char pg[20];
    snprintf(pg, sizeof(pg), "Tap: Page %u/2", _fleetPage + 1);
    _tft->drawString(pg, 10, 225);
  } else {
    _tft->drawString("Tap any printer for details", 10, 225);
  }

  // Auto-cycle toggle pill
  uint16_t cycBg = _settings->autoCycle ? Theme::BAMBU_GREEN : Theme::CARD;
  uint16_t cycFg = _settings->autoCycle ? Theme::BG : Theme::MUTED;
  _tft->fillRoundRect(204, 214, 108, 22, 5, cycBg);
  if (!_settings->autoCycle) _tft->drawRoundRect(204, 214, 108, 22, 5, Theme::BORDER);
  _tft->setTextDatum(MC_DATUM);
  _tft->setTextColor(cycFg, cycBg);
  _tft->drawString(_settings->autoCycle ? "Cycle: ON" : "Cycle: OFF", 258, 225);

  _tft->endWrite();
}

// ============================================================================
//  Screen Drawing: Settings
// ============================================================================

void UiManager::drawSettingsScreen(const String& ipStr) {
  _tft->startWrite();
  _tft->fillScreen(Theme::BG);

  // Header with Back button
  _tft->fillRect(0, 0, 320, 32, Theme::HEADER);
  _tft->drawFastHLine(0, 32, 320, Theme::BORDER);
  _tft->fillRoundRect(6, 4, 74, 24, 5, Theme::CARD);
  _tft->drawRoundRect(6, 4, 74, 24, 5, Theme::BORDER);
  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::TEXT, Theme::CARD);
  _tft->drawString("< Back", 43, 16);

  _tft->setTextColor(Theme::TEXT, Theme::HEADER);
  _tft->drawString("Display & System Settings", 196, 16);

  auto drawToggleBtn = [&](int16_t bx, int16_t by, const char* title, const char* val, bool active) {
    uint16_t border = active ? Theme::BAMBU_GREEN : Theme::BORDER;
    _tft->fillRoundRect(bx, by, 145, 44, 7, Theme::CARD);
    _tft->drawRoundRect(bx, by, 145, 44, 7, border);
    _tft->setTextDatum(MC_DATUM);
    _tft->setFont(&fonts::Font2);
    _tft->setTextColor(Theme::MUTED, Theme::CARD);
    _tft->drawString(title, bx + 72, by + 13);
    _tft->setTextColor(active ? Theme::BAMBU_GREEN : Theme::TEXT, Theme::CARD);
    _tft->drawString(val, bx + 72, by + 31);
  };

  char brightBuf[12];
  snprintf(brightBuf, sizeof(brightBuf), "%u%%", (unsigned int)((_settings->brightness * 100) / 255));
  drawToggleBtn(10,  40, "Backlight",      brightBuf,                                         true);
  drawToggleBtn(165, 40, "Invert Colors",  _settings->invertColors ? "ON" : "OFF",            _settings->invertColors);
  drawToggleBtn(10,  92, "Orientation",    _settings->rotation == 1 ? "USB Right" : "USB Left", false);
  drawToggleBtn(165, 92, "RGB Status LED", _settings->rgbLedEnabled ? "ON" : "OFF",           _settings->rgbLedEnabled);

  char cycBuf[16];
  if (_settings->autoCycle) snprintf(cycBuf, sizeof(cycBuf), "ON (%us)", _settings->cycleSeconds);
  else snprintf(cycBuf, sizeof(cycBuf), "OFF");
  drawToggleBtn(10,  144, "Auto-Cycle",      cycBuf,           _settings->autoCycle);
  drawToggleBtn(165, 144, "Touchscreen",     "Calibrate...",   false);

  // Bottom Web UI IP + WiFi Reset
  _tft->fillRoundRect(10, 196, 194, 38, 6, Theme::CARD_DARK);
  _tft->drawRoundRect(10, 196, 194, 38, 6, Theme::BORDER);
  _tft->setTextDatum(TL_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::MUTED, Theme::CARD_DARK);
  _tft->drawString("Web Config UI:", 18, 200);
  _tft->setTextColor(Theme::CYAN, Theme::CARD_DARK);
  _tft->drawString("http://" + ipStr, 18, 216);

  uint16_t rstBg = _confirmWifiReset ? Theme::RED : Theme::CARD;
  _tft->fillRoundRect(212, 196, 98, 38, 6, rstBg);
  _tft->drawRoundRect(212, 196, 98, 38, 6, Theme::RED);
  _tft->setTextDatum(MC_DATUM);
  _tft->setTextColor(Theme::TEXT, rstBg);
  _tft->drawString(_confirmWifiReset ? "Tap Again!" : "Reset WiFi", 261, 215);

  _tft->endWrite();
}

// ============================================================================
//  Interactive 4-Corner Touch Calibration
// ============================================================================

void UiManager::runTouchCalibration() {
  _tft->fillScreen(Theme::BG);
  _tft->setTextDatum(MC_DATUM);
  _tft->setFont(&fonts::Font2);
  _tft->setTextColor(Theme::TEXT, Theme::BG);
  _tft->drawString("Touch Calibration", 160, 100);
  _tft->setTextColor(Theme::MUTED, Theme::BG);
  _tft->drawString("Tap each corner target carefully...", 160, 126);

  uint16_t calData[8] = {0};
  _tft->calibrateTouch(calData, Theme::BAMBU_GREEN, Theme::BG, 18);

  memcpy(_settings->touchCalData, calData, sizeof(calData));
  _settings->touchCalValid = true;
  _tft->setTouchCalibrate(_settings->touchCalData);
  Storage::saveTouchCalibration(*_settings);

  _tft->fillScreen(Theme::BG);
  _tft->setTextColor(Theme::BAMBU_GREEN, Theme::BG);
  _tft->drawString("Calibration Saved!", 160, 120);
  delay(700);
}

// ============================================================================
//  Helpers
// ============================================================================

void UiManager::selectNextPrinter(int8_t dir) {
  if (!_settings || _settings->printerCount == 0) return;
  int8_t cur = _mqtt ? _mqtt->getActivePrinter() : 0;
  uint8_t n = _settings->printerCount > MAX_PRINTERS ? MAX_PRINTERS : _settings->printerCount;
  for (uint8_t step = 1; step <= n; step++) {
    int8_t next = (cur + (dir > 0 ? step : (n - step))) % n;
    if (_settings->printers[next].enabled) {
      _mqtt->setActivePrinter(next);
      _fullRedraw = true;
      return;
    }
  }
}

void UiManager::updateStatusLed(bool apMode) {
  if (!_led) return;
  if (apMode) {
    _led->setMode(StatusLed::LED_SETUP_AP);
    return;
  }
  if (!_mqtt || !_settings || _settings->printerCount == 0) {
    _led->setMode(StatusLed::LED_IDLE);
    return;
  }

  int8_t idx = _mqtt->getActivePrinter();
  if (idx < 0 || idx >= _settings->printerCount) {
    _led->setMode(StatusLed::LED_IDLE);
    return;
  }

  PrinterState st;
  _mqtt->getPrinterState(idx, st);

  if (st.printError != 0 || strcmp(st.gcodeState, "FAILED") == 0) {
    _led->setMode(StatusLed::LED_ERROR);
  } else if (strcmp(st.gcodeState, "PAUSE") == 0) {
    _led->setMode(StatusLed::LED_PAUSED);
  } else if (strcmp(st.gcodeState, "RUNNING") == 0) {
    _led->setMode(StatusLed::LED_PRINTING);
  } else if (strcmp(st.gcodeState, "PREPARE") == 0) {
    _led->setMode(StatusLed::LED_PREPARING);
  } else if (strcmp(st.gcodeState, "FINISH") == 0) {
    _led->setMode(StatusLed::LED_FINISHED);
  } else {
    _led->setMode(StatusLed::LED_IDLE);
  }
}

uint16_t UiManager::stateColor(const PrinterState& st) const {
  if (!st.connected && !st.hasData)             return Theme::SLATE;
  if (st.printError != 0)                       return Theme::RED;
  if (strcmp(st.gcodeState, "RUNNING") == 0)    return Theme::BAMBU_GREEN;
  if (strcmp(st.gcodeState, "PREPARE") == 0)    return Theme::CYAN;
  if (strcmp(st.gcodeState, "PAUSE") == 0)      return Theme::AMBER;
  if (strcmp(st.gcodeState, "FINISH") == 0)     return Theme::TEAL;
  if (strcmp(st.gcodeState, "FAILED") == 0)     return Theme::RED;
  return Theme::SLATE;
}

const char* UiManager::stateLabel(const PrinterState& st) const {
  if (!st.connected && !st.hasData)             return "OFFLINE";
  if (st.printError != 0)                       return "ERROR";
  if (strcmp(st.gcodeState, "RUNNING") == 0)    return "PRINTING";
  if (strcmp(st.gcodeState, "PREPARE") == 0)    return "PREPARE";
  if (strcmp(st.gcodeState, "PAUSE") == 0)      return "PAUSED";
  if (strcmp(st.gcodeState, "FINISH") == 0)     return "DONE";
  if (strcmp(st.gcodeState, "FAILED") == 0)     return "FAILED";
  return "IDLE";
}

void UiManager::formatDuration(uint16_t minutes, char* out, size_t len) {
  if (minutes >= 60) {
    snprintf(out, len, "%uh %02um", minutes / 60, minutes % 60);
  } else {
    snprintf(out, len, "%um", minutes);
  }
}

void UiManager::formatEta(uint16_t remainingMin, char* out, size_t len) const {
  time_t nowSec = time(nullptr);
  // Valid NTP time is > year 2023
  if (nowSec < 1700000000L) {
    out[0] = '\0';
    return;
  }
  time_t etaSec = nowSec + (time_t)remainingMin * 60L;
  struct tm tmBuf;
  localtime_r(&etaSec, &tmBuf);
  snprintf(out, len, "%02d:%02d", tmBuf.tm_hour, tmBuf.tm_min);
}

uint16_t UiManager::rgb888To565(uint32_t rgb) {
  uint8_t r = (rgb >> 16) & 0xFF;
  uint8_t g = (rgb >> 8) & 0xFF;
  uint8_t b = rgb & 0xFF;
  return ((r & 0xF8) << 8) | ((g & 0xFC) << 3) | (b >> 3);
}
