#pragma once

#include <Arduino.h>
#include "Config.h"
#include "DisplayDriver.h"
#include "BambuMqtt.h"
#include "StatusLed.h"

// ============================================================================
//  UiManager — 320x240 Landscape Touchscreen Dashboard for Heemol 2.8" ST7789
//  Screens: Detail View, Fleet Overview Grid, Settings, Setup AP, Touch Cal
// ============================================================================

enum UiScreen : uint8_t {
  SCREEN_BOOT = 0,
  SCREEN_SETUP_AP,
  SCREEN_NO_PRINTERS,
  SCREEN_DETAIL,
  SCREEN_FLEET,
  SCREEN_SETTINGS
};

class UiManager {
public:
  void begin(LGFX_CYD* tft, DeviceSettings* settings, BambuMqttManager* mqtt, StatusLed* led);

  void applyDisplaySettings();
  void setScreen(UiScreen screen);
  UiScreen getScreen() const { return _screen; }

  void showBootSplash(const char* statusLine);
  void forceFullRedraw() { _fullRedraw = true; }

  // Call continuously from Arduino loop()
  void update(bool wifiConnected, bool apMode, const String& ipStr);

  // Returns true once if user tapped "Reset WiFi" in Settings
  bool consumeWifiResetRequest();

private:
  LGFX_CYD*         _tft      = nullptr;
  DeviceSettings*   _settings = nullptr;
  BambuMqttManager* _mqtt     = nullptr;
  StatusLed*        _led      = nullptr;

  UiScreen      _screen            = SCREEN_BOOT;
  bool          _fullRedraw        = true;
  uint32_t      _lastMqttCounter   = 0xFFFFFFFF;
  unsigned long _lastPeriodicMs    = 0;
  unsigned long _lastTouchMs       = 0;
  unsigned long _lastCycleMs       = 0;
  uint8_t       _fleetPage         = 0;
  bool          _confirmWifiReset  = false;
  bool          _wifiResetReq      = false;

  // Cached state for flicker-free partial updates on Detail screen
  int8_t        _lastDrawnPrinter  = -1;
  PrinterState  _cachedState;

  void handleTouch(bool wifiConnected, bool apMode, const String& ipStr);
  void handleDetailTouch(uint16_t x, uint16_t y);
  void handleFleetTouch(uint16_t x, uint16_t y);
  void handleSettingsTouch(uint16_t x, uint16_t y);
  void handleSetupTouch(uint16_t x, uint16_t y);

  void drawSetupApScreen(const String& ipStr);
  void drawNoPrintersScreen(const String& ipStr);
  void drawDetailScreen(bool full);
  void drawFleetScreen(bool full);
  void drawSettingsScreen(const String& ipStr);
  void runTouchCalibration();

  // Detail screen modular widgets
  void drawHeader(const char* title, const char* badgeText, uint16_t badgeColor, bool showGridBtn, bool showGearBtn);
  void drawDetailJobStrip(const PrinterState& st);
  void drawDetailProgressCard(const PrinterState& st);
  void drawDetailTempCards(const PrinterState& st);
  void drawDetailAmsStrip(const PrinterConfig& cfg, const PrinterState& st);
  void drawDetailBottomBar();

  // Helpers
  void selectNextPrinter(int8_t dir);
  void updateStatusLed(bool apMode);
  uint16_t stateColor(const PrinterState& st) const;
  const char* stateLabel(const PrinterState& st) const;
  static void formatDuration(uint16_t minutes, char* out, size_t len);
  void formatEta(uint16_t remainingMin, char* out, size_t len) const;
  static uint16_t rgb888To565(uint32_t rgb);
};
