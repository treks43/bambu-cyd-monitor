// ============================================================================
//  BambuCYDMonitor — Bambu Lab Multi-Printer Monitor for Heemol 2.8" ESP32
//  Hardware: ESP32-2432S028R (CYD) — 2.8" 320x240 ST7789 TFT + XPT2046 Touch
//
//  Required Libraries (Arduino Library Manager or PlatformIO):
//    1. LovyanGFX    (by lovyan03)
//    2. ArduinoJson  (by Benoit Blanchon, v7.x)
//
//  Board Selection in Arduino IDE:
//    "ESP32 Dev Module" (esp32 by Espressif Systems)
//    Partition Scheme: "Default 4MB with spiffs (1.2MB APP/1.5MB SPIFFS)"
//                      or "Huge APP (3MB No OTA/1MB SPIFFS)"
// ============================================================================

#include <Arduino.h>
#include <WiFi.h>
#include <ESPmDNS.h>
#include <time.h>

#include "Config.h"
#include "Storage.h"
#include "DisplayDriver.h"
#include "StatusLed.h"
#include "BambuMqtt.h"
#include "UiManager.h"
#include "WebPortal.h"

static LGFX_CYD         g_tft;
static DeviceSettings   g_settings;
static StatusLed        g_led;
static BambuMqttManager g_mqtt;
static UiManager        g_ui;
static WebPortal        g_web;

static bool             g_apMode          = false;
static unsigned long    g_pendingRebootAt = 0;
static unsigned long    g_lastWifiCheckMs = 0;

static void startApMode() {
  g_apMode = true;
  WiFi.disconnect(true);
  delay(100);
  WiFi.mode(WIFI_AP_STA);
  WiFi.softAP(AP_SSID);
  delay(200);

  String apIp = WiFi.softAPIP().toString();
  Serial.printf("[WIFI] AP Setup Mode started: SSID=%s IP=%s\n", AP_SSID, apIp.c_str());

  g_web.begin(&g_settings, &g_mqtt, true, [](bool wifiChanged) {
    g_ui.applyDisplaySettings();
    if (wifiChanged) {
      g_pendingRebootAt = millis() + 1200;
    }
  });
  g_ui.setScreen(SCREEN_SETUP_AP);
}

static void onStaSettingsChanged(bool wifiChanged) {
  g_ui.applyDisplaySettings();
  configTime(g_settings.tzOffsetSec, 0, "pool.ntp.org", "time.nist.gov");
  g_mqtt.notifyConfigChanged();

  if (wifiChanged) {
    g_pendingRebootAt = millis() + 1200;
    return;
  }

  if (g_settings.printerCount == 0) {
    g_ui.setScreen(SCREEN_NO_PRINTERS);
  } else if (g_ui.getScreen() == SCREEN_NO_PRINTERS) {
    g_mqtt.setActivePrinter(0);
    g_ui.setScreen(SCREEN_DETAIL);
  } else {
    g_ui.forceFullRedraw();
  }
}

void setup() {
  Serial.begin(115200);
  delay(200);
  Serial.println("\n=== BambuCYDMonitor v" APP_VERSION " ===");

  g_led.begin();
  Storage::load(g_settings);
  g_ui.begin(&g_tft, &g_settings, &g_mqtt, &g_led);
  g_ui.showBootSplash("Initializing...");

  // Hold touchscreen during boot to force WiFi Setup Portal
  uint16_t tx = 0, ty = 0;
  if (g_tft.getTouch(&tx, &ty)) {
    g_ui.showBootSplash("Touch held: Entering Setup Mode...");
    delay(800);
    startApMode();
    return;
  }

  if (g_settings.wifiSsid[0] == '\0') {
    startApMode();
    return;
  }

  // Attempt STA WiFi connection
  WiFi.mode(WIFI_STA);
  WiFi.setHostname(MDNS_HOST);
  WiFi.begin(g_settings.wifiSsid, g_settings.wifiPass);

  char msg[64];
  snprintf(msg, sizeof(msg), "Connecting to %s...", g_settings.wifiSsid);
  g_ui.showBootSplash(msg);

  unsigned long startMs = millis();
  while (WiFi.status() != WL_CONNECTED && (millis() - startMs) < 16000) {
    delay(250);
    // Allow tapping screen during slow WiFi connect to jump to Setup AP
    if (g_tft.getTouch(&tx, &ty) && (millis() - startMs) > 2500) {
      startApMode();
      return;
    }
  }

  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("[WIFI] Failed to connect, falling back to AP Setup Mode");
    startApMode();
    return;
  }

  String ipStr = WiFi.localIP().toString();
  Serial.printf("[WIFI] Connected! IP=%s RSSI=%d\n", ipStr.c_str(), WiFi.RSSI());

  if (MDNS.begin(MDNS_HOST)) {
    MDNS.addService("http", "tcp", 80);
    Serial.println("[MDNS] Started: http://" MDNS_HOST ".local");
  }

  // Sync NTP clock for print finish ETA
  configTime(g_settings.tzOffsetSec, 0, "pool.ntp.org", "time.nist.gov");

  // Start background Bambu MQTT task on Core 0
  g_mqtt.begin(&g_settings);

  // Start Web Config Dashboard on port 80
  g_web.begin(&g_settings, &g_mqtt, false, onStaSettingsChanged);

  if (g_settings.printerCount > 0) {
    g_mqtt.setActivePrinter(0);
    g_ui.setScreen(SCREEN_DETAIL);
  } else {
    g_ui.setScreen(SCREEN_NO_PRINTERS);
  }
}

void loop() {
  g_web.handleClient();
  g_led.update();

  bool wifiOk = (!g_apMode && WiFi.status() == WL_CONNECTED);
  String ipStr = g_apMode ? WiFi.softAPIP().toString() : WiFi.localIP().toString();

  g_ui.update(wifiOk, g_apMode, ipStr);

  // Handle user-triggered WiFi reset from touchscreen Settings
  if (g_ui.consumeWifiResetRequest()) {
    g_ui.showBootSplash("Clearing WiFi & Rebooting...");
    Storage::clearWifi(g_settings);
    delay(600);
    ESP.restart();
  }

  // Handle deferred reboot after WiFi credentials updated via Web UI
  if (g_pendingRebootAt > 0 && millis() >= g_pendingRebootAt) {
    g_ui.showBootSplash("Applying WiFi & Rebooting...");
    delay(300);
    ESP.restart();
  }

  // Auto-reconnect WiFi if router drops in STA mode
  if (!g_apMode && (millis() - g_lastWifiCheckMs >= 10000)) {
    g_lastWifiCheckMs = millis();
    if (WiFi.status() != WL_CONNECTED) {
      Serial.println("[WIFI] Connection lost, reconnecting...");
      WiFi.reconnect();
    }
  }

  delay(8);
}
