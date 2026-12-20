#pragma once

#include <Arduino.h>
#include <WebServer.h>
#include <DNSServer.h>
#include "Config.h"
#include "BambuMqtt.h"

// ============================================================================
//  WebPortal — Built-in Captive Portal (AP Mode) & Live Config Dashboard (STA)
//  Accessible at http://192.168.4.1 (AP) or http://<IP>/ & http://bambumonitor.local
// ============================================================================

class WebPortal {
public:
  using SettingsChangedCb = void (*)(bool wifiChanged);

  void begin(DeviceSettings* settings, BambuMqttManager* mqtt, bool apMode, SettingsChangedCb cb);
  void handleClient();
  void stop();

private:
  WebServer         _server{80};
  DNSServer         _dns;
  DeviceSettings*   _settings = nullptr;
  BambuMqttManager* _mqtt     = nullptr;
  SettingsChangedCb _onChange = nullptr;
  bool              _apMode   = false;
  bool              _running  = false;

  void handleRoot();
  void handleGetConfig();
  void handleGetStatus();
  void handleWifiScan();
  void handleSave();
  void handleReboot();
  void handleNotFound();
};
