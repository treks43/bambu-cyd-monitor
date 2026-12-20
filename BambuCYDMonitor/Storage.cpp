#include "Storage.h"
#include <Preferences.h>

static const char* NVS_NS = "bambucyd";

static void setDefaults(DeviceSettings& s) {
  memset(&s, 0, sizeof(s));
  strlcpy(s.wifiSsid, DEFAULT_WIFI_SSID, sizeof(s.wifiSsid));
  strlcpy(s.wifiPass, DEFAULT_WIFI_PASS, sizeof(s.wifiPass));
  s.tzOffsetSec    = 0;
  s.brightness     = 220;
  s.rotation       = 1;      // Landscape, USB port on right
  s.invertColors   = false;  // Toggleable live in Settings if ST7789 batch needs inversion
  s.rgbLedEnabled  = true;
  s.autoCycle      = false;
  s.cycleSeconds   = 20;
  s.touchCalValid  = false;
  s.printerCount   = 0;
}

void Storage::load(DeviceSettings& s) {
  setDefaults(s);

  Preferences prefs;
  if (!prefs.begin(NVS_NS, true)) {
    return;
  }

  prefs.getString("ssid", s.wifiSsid, sizeof(s.wifiSsid));
  prefs.getString("pass", s.wifiPass, sizeof(s.wifiPass));
  s.tzOffsetSec   = prefs.getInt("tz", 0);
  s.brightness    = prefs.getUChar("bright", 220);
  if (s.brightness < 20) s.brightness = 20;
  s.rotation      = prefs.getUChar("rot", 1);
  if (s.rotation != 1 && s.rotation != 3) s.rotation = 1;
  s.invertColors  = prefs.getBool("inv", false);
  s.rgbLedEnabled = prefs.getBool("led", true);
  s.autoCycle     = prefs.getBool("cycle", false);
  s.cycleSeconds  = prefs.getUShort("cycsec", 20);
  if (s.cycleSeconds < 10 || s.cycleSeconds > 120) s.cycleSeconds = 20;

  s.touchCalValid = prefs.getBool("tcal_ok", false);
  if (s.touchCalValid) {
    size_t len = prefs.getBytes("tcal", s.touchCalData, sizeof(s.touchCalData));
    if (len != sizeof(s.touchCalData)) {
      s.touchCalValid = false;
    }
  }

  s.printerCount = prefs.getUChar("pcount", 0);
  if (s.printerCount > MAX_PRINTERS) s.printerCount = MAX_PRINTERS;

  for (uint8_t i = 0; i < s.printerCount; i++) {
    char key[16];
    snprintf(key, sizeof(key), "p%u_en", i);
    s.printers[i].enabled = prefs.getBool(key, true);

    snprintf(key, sizeof(key), "p%u_nm", i);
    prefs.getString(key, s.printers[i].name, sizeof(s.printers[i].name));

    snprintf(key, sizeof(key), "p%u_ip", i);
    prefs.getString(key, s.printers[i].ip, sizeof(s.printers[i].ip));

    snprintf(key, sizeof(key), "p%u_sn", i);
    prefs.getString(key, s.printers[i].serial, sizeof(s.printers[i].serial));

    snprintf(key, sizeof(key), "p%u_ac", i);
    prefs.getString(key, s.printers[i].accessCode, sizeof(s.printers[i].accessCode));
  }

  prefs.end();
}

void Storage::save(const DeviceSettings& s) {
  Preferences prefs;
  if (!prefs.begin(NVS_NS, false)) return;

  prefs.putString("ssid", s.wifiSsid);
  prefs.putString("pass", s.wifiPass);
  prefs.putInt("tz", s.tzOffsetSec);
  prefs.putUChar("bright", s.brightness);
  prefs.putUChar("rot", s.rotation);
  prefs.putBool("inv", s.invertColors);
  prefs.putBool("led", s.rgbLedEnabled);
  prefs.putBool("cycle", s.autoCycle);
  prefs.putUShort("cycsec", s.cycleSeconds);

  prefs.putBool("tcal_ok", s.touchCalValid);
  if (s.touchCalValid) {
    prefs.putBytes("tcal", s.touchCalData, sizeof(s.touchCalData));
  }

  uint8_t count = s.printerCount > MAX_PRINTERS ? MAX_PRINTERS : s.printerCount;
  prefs.putUChar("pcount", count);

  for (uint8_t i = 0; i < MAX_PRINTERS; i++) {
    char key[16];
    if (i < count) {
      snprintf(key, sizeof(key), "p%u_en", i); prefs.putBool(key, s.printers[i].enabled);
      snprintf(key, sizeof(key), "p%u_nm", i); prefs.putString(key, s.printers[i].name);
      snprintf(key, sizeof(key), "p%u_ip", i); prefs.putString(key, s.printers[i].ip);
      snprintf(key, sizeof(key), "p%u_sn", i); prefs.putString(key, s.printers[i].serial);
      snprintf(key, sizeof(key), "p%u_ac", i); prefs.putString(key, s.printers[i].accessCode);
    } else {
      snprintf(key, sizeof(key), "p%u_en", i); prefs.remove(key);
      snprintf(key, sizeof(key), "p%u_nm", i); prefs.remove(key);
      snprintf(key, sizeof(key), "p%u_ip", i); prefs.remove(key);
      snprintf(key, sizeof(key), "p%u_sn", i); prefs.remove(key);
      snprintf(key, sizeof(key), "p%u_ac", i); prefs.remove(key);
    }
  }

  prefs.end();
}

void Storage::saveDisplaySettings(const DeviceSettings& s) {
  Preferences prefs;
  if (!prefs.begin(NVS_NS, false)) return;
  prefs.putUChar("bright", s.brightness);
  prefs.putUChar("rot", s.rotation);
  prefs.putBool("inv", s.invertColors);
  prefs.putBool("led", s.rgbLedEnabled);
  prefs.putBool("cycle", s.autoCycle);
  prefs.putUShort("cycsec", s.cycleSeconds);
  prefs.end();
}

void Storage::saveTouchCalibration(const DeviceSettings& s) {
  Preferences prefs;
  if (!prefs.begin(NVS_NS, false)) return;
  prefs.putBool("tcal_ok", s.touchCalValid);
  if (s.touchCalValid) {
    prefs.putBytes("tcal", s.touchCalData, sizeof(s.touchCalData));
  }
  prefs.end();
}

void Storage::clearWifi(DeviceSettings& s) {
  s.wifiSsid[0] = '\0';
  s.wifiPass[0] = '\0';
  Preferences prefs;
  if (prefs.begin(NVS_NS, false)) {
    prefs.remove("ssid");
    prefs.remove("pass");
    prefs.end();
  }
}

void Storage::factoryReset(DeviceSettings& s) {
  Preferences prefs;
  if (prefs.begin(NVS_NS, false)) {
    prefs.clear();
    prefs.end();
  }
  setDefaults(s);
}
