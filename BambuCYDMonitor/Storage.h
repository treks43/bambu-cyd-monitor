#pragma once

#include "Config.h"

namespace Storage {
  void load(DeviceSettings& settings);
  void save(const DeviceSettings& settings);
  void saveDisplaySettings(const DeviceSettings& settings);
  void saveTouchCalibration(const DeviceSettings& settings);
  void clearWifi(DeviceSettings& settings);
  void factoryReset(DeviceSettings& settings);
}
