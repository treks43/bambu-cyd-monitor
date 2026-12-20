#pragma once

#include <Arduino.h>

// ============================================================================
//  BambuCYDMonitor — Configuration & Data Models
//  Target Hardware: Heemol / ESP32-2432S028R (2.8" 320x240 ST7789 + XPT2046)
// ============================================================================

#define APP_NAME            "BambuMonitor"
#define APP_VERSION         "1.0.0"
#define AP_SSID             "BambuMonitor-Setup"
#define MDNS_HOST           "bambumonitor"

#define MAX_PRINTERS        6
#define MAX_AMS_TRAYS       4

// Onboard CYD RGB LED pins (active-LOW: LOW = ON, HIGH = OFF)
#define CYD_LED_R           4
#define CYD_LED_G           16
#define CYD_LED_B           17

// Onboard CYD ambient light sensor (LDR)
#define CYD_LDR_PIN         34

// Optional compile-time defaults (leave empty to configure via Web Portal)
#define DEFAULT_WIFI_SSID   ""
#define DEFAULT_WIFI_PASS   ""

// Printer configuration stored in NVS
struct PrinterConfig {
  bool     enabled;
  char     name[24];
  char     ip[40];
  char     serial[24];
  char     accessCode[16];
};

// AMS filament tray telemetry
struct AmsTrayState {
  bool     present;
  uint32_t colorRgb;      // 0xRRGGBB
  char     type[12];      // e.g. "PLA", "PETG", "ABS"
  int8_t   remainPct;     // -1 if unknown, 0..100
};

// Live runtime telemetry for a single Bambu Lab printer
struct PrinterState {
  bool          connected;
  bool          hasData;
  unsigned long lastUpdateMs;
  unsigned long lastAttemptMs;
  char          lastError[32];

  // Job / status
  char          gcodeState[16];     // IDLE, PREPARE, RUNNING, PAUSE, FINISH, FAILED
  int16_t       stageCode;          // stg_cur (-1 = none)
  char          subtaskName[64];
  uint8_t       progressPct;        // mc_percent 0..100
  uint16_t      remainingMin;       // mc_remaining_time (minutes)
  uint16_t      layerNum;           // layer_num
  uint16_t      totalLayers;        // total_layer_num
  uint8_t       speedLevel;         // spd_lvl: 1=Silent, 2=Std, 3=Sport, 4=Ludicrous
  uint32_t      printError;         // print_error (0 = no error)

  // Temperatures (°C)
  float         nozzleTemp;
  float         nozzleTarget;
  float         bedTemp;
  float         bedTarget;
  float         chamberTemp;
  bool          hasChamberTemp;

  // Fans (0..100%)
  uint8_t       partFanPct;         // cooling_fan_speed (0..15 -> 0..100%)
  uint8_t       auxFanPct;          // big_fan1_speed    (0..15 -> 0..100%)

  // AMS (active/primary unit)
  bool          hasAms;
  int8_t        amsHumidity;        // 1..5 index (or -1 unknown)
  float         amsTemp;
  int16_t       activeTray;         // tray_now (0..3 for AMS 0, 254=external, 255=none)
  AmsTrayState  trays[MAX_AMS_TRAYS];
};

// Persistent device & display settings stored in NVS
struct DeviceSettings {
  char     wifiSsid[36];
  char     wifiPass[64];
  int32_t  tzOffsetSec;        // Timezone offset from UTC in seconds (e.g. -18000 for EST, 7200 for UTC+2)
  uint8_t  brightness;         // 20..255
  uint8_t  rotation;           // 1 (USB right) or 3 (USB left)
  bool     invertColors;       // ST7789 batch toggle
  bool     rgbLedEnabled;      // Onboard status LED
  bool     autoCycle;          // Automatically cycle active printers
  uint16_t cycleSeconds;       // Seconds between printer switches (10..120)
  bool     touchCalValid;
  uint16_t touchCalData[8];    // LovyanGFX 8-value calibration array

  uint8_t       printerCount;
  PrinterConfig printers[MAX_PRINTERS];
};

// Helper to translate Bambu stg_cur code to a concise human-readable label
inline const char* bambuStageName(int16_t stg) {
  switch (stg) {
    case 0:  return "Printing";
    case 1:  return "Auto Bed Leveling";
    case 2:  return "Preheating Bed";
    case 3:  return "Vibration Calib.";
    case 4:  return "Changing Filament";
    case 5:  return "M400 Pause";
    case 6:  return "Filament Runout!";
    case 7:  return "Heating Hotend";
    case 8:  return "Calib. Extrusion";
    case 9:  return "Scanning Bed";
    case 10: return "Inspect 1st Layer";
    case 11: return "Check Build Plate";
    case 12: return "Calib. Micro Lidar";
    case 13: return "Homing Toolhead";
    case 14: return "Cleaning Nozzle";
    case 15: return "Check Extruder Temp";
    case 16: return "Paused by User";
    case 17: return "Front Cover Open!";
    case 18: return "Calib. Micro Lidar";
    case 19: return "Flow Calibration";
    case 20: return "Nozzle Temp Error!";
    case 21: return "Bed Temp Error!";
    case 22: return "Unloading Filament";
    case 23: return "Skipped Step Pause";
    case 24: return "Loading Filament";
    case 25: return "Motor Noise Calib.";
    case 26: return "AMS Lost Pause!";
    case 27: return "Low Fan Speed!";
    case 28: return "Chamber Temp Err!";
    case 29: return "Cooling Chamber";
    case 30: return "Paused by G-code";
    case 31: return "Motor Noise Calib.";
    case 32: return "Nozzle Clump Err!";
    default: return "";
  }
}

inline const char* bambuSpeedName(uint8_t lvl) {
  switch (lvl) {
    case 1:  return "SILENT";
    case 2:  return "STD";
    case 3:  return "SPORT";
    case 4:  return "LUDIC";
    default: return "STD";
  }
}
