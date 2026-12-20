#pragma once

#include <Arduino.h>
#include "Config.h"

// ============================================================================
//  BambuMqttManager
//  Background FreeRTOS Core-0 task managing local TLS MQTT (port 8883)
//  connections to up to MAX_PRINTERS Bambu Lab printers using a single
//  WiFiClientSecure socket + zero-copy streaming ArduinoJson filter.
// ============================================================================

class BambuMqttManager {
public:
  BambuMqttManager();

  // Initialize state and launch background worker task on Core 0
  void begin(const DeviceSettings* settings);

  // Notify manager that printer configuration changed (reloads cleanly)
  void notifyConfigChanged();

  // Focus on a specific printer (persistent real-time MQTT connection)
  void setActivePrinter(int8_t index);
  int8_t getActivePrinter() const;

  // Enable/disable fleet polling mode (round-robin snapshots for Overview grid)
  void setFleetMode(bool enabled);
  bool isFleetMode() const;

  // Thread-safe copy of a printer's live telemetry
  bool getPrinterState(uint8_t index, PrinterState& out) const;

  // Monotonically increasing counter incremented whenever any telemetry updates
  uint32_t getUpdateCounter() const;

  // Index of the printer the worker is currently connected to (-1 if none)
  int8_t getConnectedIndex() const;

private:
  static void taskEntry(void* param);
  void taskLoop();

  void resetAllStates();
  int8_t findNextEnabledPrinter(int8_t afterIndex) const;
  uint8_t countEnabledPrinters() const;

  const DeviceSettings* _settings = nullptr;
  SemaphoreHandle_t     _mutex    = nullptr;
  TaskHandle_t          _task     = nullptr;

  PrinterState      _states[MAX_PRINTERS];
  volatile int8_t   _targetIndex     = 0;
  volatile int8_t   _connectedIndex  = -1;
  volatile bool     _fleetMode       = false;
  volatile bool     _configDirty     = false;
  volatile uint32_t _updateCounter   = 0;
};
