#include "BambuMqtt.h"

#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <ArduinoJson.h>

// ============================================================================
//  Bounded Stream wrapper so ArduinoJson parses directly from WiFiClientSecure
//  without allocating a 20KB+ contiguous RAM buffer for Bambu pushall packets.
// ============================================================================
class LimitedTlsStream : public Stream {
public:
  LimitedTlsStream(WiFiClientSecure& client, uint32_t remaining, uint32_t timeoutMs = 4000)
    : _client(client), _remaining(remaining), _deadlineMs(millis() + timeoutMs) {}

  int available() override {
    if (_remaining == 0) return 0;
    int a = _client.available();
    if (a < 0) return 0;
    return (uint32_t)a < _remaining ? a : (int)_remaining;
  }

  int read() override {
    if (_remaining == 0) return -1;
    while (_client.available() == 0) {
      if (!_client.connected() || (int32_t)(millis() - _deadlineMs) > 0) {
        return -1;
      }
      vTaskDelay(1);
    }
    int c = _client.read();
    if (c >= 0) {
      _remaining--;
    }
    return c;
  }

  using Stream::readBytes;

  size_t readBytes(char* buffer, size_t length) {
    size_t total = 0;
    while (total < length && _remaining > 0) {
      size_t want = length - total;
      if (want > _remaining) want = _remaining;
      int avail = _client.available();
      if (avail > 0) {
        if ((size_t)avail < want) want = (size_t)avail;
        int got = _client.read((uint8_t*)(buffer + total), want);
        if (got > 0) {
          total += (size_t)got;
          _remaining -= (uint32_t)got;
        }
      } else {
        if (!_client.connected() || (int32_t)(millis() - _deadlineMs) > 0) {
          break;
        }
        vTaskDelay(1);
      }
    }
    return total;
  }

  int peek() override {
    if (_remaining == 0) return -1;
    return _client.peek();
  }

  size_t write(uint8_t) override { return 0; }

  // Consume any unread bytes remaining in this MQTT packet so framing stays aligned
  void drain() {
    uint8_t scratch[128];
    while (_remaining > 0) {
      int avail = _client.available();
      if (avail > 0) {
        uint32_t n = _remaining < sizeof(scratch) ? _remaining : sizeof(scratch);
        if ((uint32_t)avail < n) n = (uint32_t)avail;
        int got = _client.read(scratch, n);
        if (got > 0) {
          _remaining -= (uint32_t)got;
        } else {
          break;
        }
      } else {
        if (!_client.connected() || (int32_t)(millis() - _deadlineMs) > 0) {
          break;
        }
        vTaskDelay(1);
      }
    }
  }

  uint32_t remaining() const { return _remaining; }

private:
  WiFiClientSecure& _client;
  uint32_t          _remaining;
  uint32_t          _deadlineMs;
};

// ============================================================================
//  Minimal, Rock-Solid MQTT 3.1.1 over WiFiClientSecure
// ============================================================================
namespace {

bool readExact(WiFiClientSecure& cli, uint8_t* dst, size_t len, uint32_t timeoutMs = 4000) {
  size_t got = 0;
  uint32_t deadline = millis() + timeoutMs;
  while (got < len) {
    int avail = cli.available();
    if (avail > 0) {
      size_t want = len - got;
      if ((size_t)avail < want) want = (size_t)avail;
      int n = cli.read(dst + got, want);
      if (n > 0) {
        got += (size_t)n;
        continue;
      }
    }
    if (!cli.connected() || (int32_t)(millis() - deadline) > 0) {
      return false;
    }
    vTaskDelay(1);
  }
  return true;
}

bool skipBytes(WiFiClientSecure& cli, uint32_t len, uint32_t timeoutMs = 4000) {
  uint8_t buf[128];
  uint32_t deadline = millis() + timeoutMs;
  while (len > 0) {
    int avail = cli.available();
    if (avail > 0) {
      uint32_t chunk = len < sizeof(buf) ? len : sizeof(buf);
      if ((uint32_t)avail < chunk) chunk = (uint32_t)avail;
      int n = cli.read(buf, chunk);
      if (n > 0) {
        len -= (uint32_t)n;
        continue;
      }
    }
    if (!cli.connected() || (int32_t)(millis() - deadline) > 0) {
      return false;
    }
    vTaskDelay(1);
  }
  return true;
}

size_t encodeVarInt(uint32_t value, uint8_t* out) {
  size_t idx = 0;
  do {
    uint8_t b = value % 128;
    value /= 128;
    if (value > 0) b |= 0x80;
    out[idx++] = b;
  } while (value > 0 && idx < 4);
  return idx;
}

bool readVarInt(WiFiClientSecure& cli, uint32_t& outLen, uint32_t timeoutMs = 4000) {
  uint32_t mult = 1;
  outLen = 0;
  for (int i = 0; i < 4; i++) {
    uint8_t b = 0;
    if (!readExact(cli, &b, 1, timeoutMs)) return false;
    outLen += (uint32_t)(b & 0x7F) * mult;
    if ((b & 0x80) == 0) return true;
    mult *= 128;
  }
  return false;
}

void writeUtf8(uint8_t* buf, size_t& pos, const char* s) {
  uint16_t len = (uint16_t)strlen(s);
  buf[pos++] = (uint8_t)(len >> 8);
  buf[pos++] = (uint8_t)(len & 0xFF);
  memcpy(buf + pos, s, len);
  pos += len;
}

bool mqttConnect(WiFiClientSecure& cli, const char* clientId, const char* user, const char* pass, uint16_t keepAliveSec) {
  uint8_t payload[256];
  size_t p = 0;

  // Variable header: MQTT 3.1.1
  payload[p++] = 0x00; payload[p++] = 0x04;
  payload[p++] = 'M';  payload[p++] = 'Q'; payload[p++] = 'T'; payload[p++] = 'T';
  payload[p++] = 0x04;           // Protocol Level 4 (3.1.1)
  payload[p++] = 0xC2;           // Username + Password + Clean Session
  payload[p++] = (uint8_t)(keepAliveSec >> 8);
  payload[p++] = (uint8_t)(keepAliveSec & 0xFF);

  writeUtf8(payload, p, clientId);
  writeUtf8(payload, p, user);
  writeUtf8(payload, p, pass);

  uint8_t header[5];
  header[0] = 0x10; // CONNECT
  size_t hlen = 1 + encodeVarInt((uint32_t)p, header + 1);

  if (cli.write(header, hlen) != hlen) return false;
  if (cli.write(payload, p) != p) return false;
  cli.flush();

  // Wait for CONNACK (0x20 0x02 flags rc)
  uint8_t ack[4];
  if (!readExact(cli, ack, 4, 5000)) return false;
  if (ack[0] != 0x20 || ack[1] != 0x02) return false;
  return ack[3] == 0x00;
}

bool mqttSubscribe(WiFiClientSecure& cli, const char* topic, uint16_t packetId) {
  uint8_t payload[128];
  size_t p = 0;
  payload[p++] = (uint8_t)(packetId >> 8);
  payload[p++] = (uint8_t)(packetId & 0xFF);
  writeUtf8(payload, p, topic);
  payload[p++] = 0x00; // QoS 0

  uint8_t header[5];
  header[0] = 0x82; // SUBSCRIBE (flags = 0010)
  size_t hlen = 1 + encodeVarInt((uint32_t)p, header + 1);

  if (cli.write(header, hlen) != hlen) return false;
  if (cli.write(payload, p) != p) return false;
  cli.flush();
  return true;
}

bool mqttPublish(WiFiClientSecure& cli, const char* topic, const char* jsonBody) {
  uint16_t tlen = (uint16_t)strlen(topic);
  uint32_t blen = (uint32_t)strlen(jsonBody);
  uint32_t rem  = 2u + tlen + blen;

  uint8_t header[5];
  header[0] = 0x30; // PUBLISH QoS 0
  size_t hlen = 1 + encodeVarInt(rem, header + 1);

  uint8_t tlenBytes[2] = { (uint8_t)(tlen >> 8), (uint8_t)(tlen & 0xFF) };

  if (cli.write(header, hlen) != hlen) return false;
  if (cli.write(tlenBytes, 2) != 2) return false;
  if (cli.write((const uint8_t*)topic, tlen) != tlen) return false;
  if (cli.write((const uint8_t*)jsonBody, blen) != blen) return false;
  cli.flush();
  return true;
}

void mqttSendPing(WiFiClientSecure& cli) {
  const uint8_t ping[2] = { 0xC0, 0x00 };
  cli.write(ping, 2);
  cli.flush();
}

void mqttSendDisconnect(WiFiClientSecure& cli) {
  if (cli.connected()) {
    const uint8_t disc[2] = { 0xE0, 0x00 };
    cli.write(disc, 2);
    cli.flush();
  }
}

uint32_t parseHexRgb(const char* hexStr) {
  if (!hexStr || strlen(hexStr) < 6) return 0x888888;
  char rgb6[7];
  memcpy(rgb6, hexStr, 6);
  rgb6[6] = '\0';
  return (uint32_t)strtoul(rgb6, nullptr, 16);
}

uint8_t parseFanPct(JsonVariantConst v) {
  int raw = v.is<const char*>() ? atoi(v.as<const char*>()) : v.as<int>();
  if (raw <= 0) return 0;
  if (raw >= 15) return 100;
  return (uint8_t)((raw * 100 + 7) / 15);
}

void cleanJobName(const char* src, char* dst, size_t dstSize) {
  if (!src || src[0] == '\0') return;
  const char* base = strrchr(src, '/');
  base = base ? (base + 1) : src;
  strlcpy(dst, base, dstSize);
  // Strip common suffixes (.gcode.3mf, .3mf, .gcode)
  char* ext = strstr(dst, ".gcode.3mf");
  if (ext) *ext = '\0';
  else {
    ext = strstr(dst, ".gcode");
    if (ext) *ext = '\0';
    else {
      ext = strstr(dst, ".3mf");
      if (ext) *ext = '\0';
    }
  }
}

void buildBambuFilter(JsonDocument& filter) {
  JsonObject p = filter["print"].to<JsonObject>();
  p["gcode_state"]          = true;
  p["stg_cur"]              = true;
  p["subtask_name"]         = true;
  p["gcode_file"]           = true;
  p["mc_percent"]           = true;
  p["mc_remaining_time"]    = true;
  p["layer_num"]            = true;
  p["total_layer_num"]      = true;
  p["spd_lvl"]              = true;
  p["print_error"]          = true;
  p["nozzle_temper"]        = true;
  p["nozzle_target_temper"] = true;
  p["bed_temper"]           = true;
  p["bed_target_temper"]    = true;
  p["chamber_temper"]       = true;
  p["cooling_fan_speed"]    = true;
  p["big_fan1_speed"]       = true;

  JsonObject ams = p["ams"].to<JsonObject>();
  ams["tray_now"]           = true;
  ams["ams_exist_bits"]     = true;
  JsonObject amsUnit = ams["ams"][0].to<JsonObject>();
  amsUnit["id"]             = true;
  amsUnit["humidity"]       = true;
  amsUnit["temp"]           = true;
  JsonObject tray = amsUnit["tray"][0].to<JsonObject>();
  tray["id"]                = true;
  tray["tray_type"]         = true;
  tray["tray_color"]        = true;
  tray["remain"]            = true;
}

void mergePrintReport(const JsonObjectConst& p, PrinterState& st) {
  if (p["gcode_state"].is<const char*>()) {
    strlcpy(st.gcodeState, p["gcode_state"].as<const char*>(), sizeof(st.gcodeState));
  }
  if (!p["stg_cur"].isNull()) {
    st.stageCode = p["stg_cur"].as<int16_t>();
  }
  if (p["subtask_name"].is<const char*>()) {
    const char* name = p["subtask_name"].as<const char*>();
    if (name && name[0] != '\0') {
      cleanJobName(name, st.subtaskName, sizeof(st.subtaskName));
    }
  } else if (st.subtaskName[0] == '\0' && p["gcode_file"].is<const char*>()) {
    const char* gf = p["gcode_file"].as<const char*>();
    if (gf && gf[0] != '\0') {
      cleanJobName(gf, st.subtaskName, sizeof(st.subtaskName));
    }
  }

  if (!p["mc_percent"].isNull()) {
    int pct = p["mc_percent"].as<int>();
    st.progressPct = (uint8_t)constrain(pct, 0, 100);
  }
  if (!p["mc_remaining_time"].isNull()) {
    int rem = p["mc_remaining_time"].as<int>();
    st.remainingMin = rem < 0 ? 0 : (uint16_t)rem;
  }
  if (!p["layer_num"].isNull()) {
    st.layerNum = p["layer_num"].as<uint16_t>();
  }
  if (!p["total_layer_num"].isNull()) {
    st.totalLayers = p["total_layer_num"].as<uint16_t>();
  }
  if (!p["spd_lvl"].isNull()) {
    st.speedLevel = p["spd_lvl"].as<uint8_t>();
  }
  if (!p["print_error"].isNull()) {
    st.printError = p["print_error"].as<uint32_t>();
  }

  if (!p["nozzle_temper"].isNull())        st.nozzleTemp   = p["nozzle_temper"].as<float>();
  if (!p["nozzle_target_temper"].isNull()) st.nozzleTarget = p["nozzle_target_temper"].as<float>();
  if (!p["bed_temper"].isNull())           st.bedTemp      = p["bed_temper"].as<float>();
  if (!p["bed_target_temper"].isNull())    st.bedTarget    = p["bed_target_temper"].as<float>();
  if (!p["chamber_temper"].isNull()) {
    float ct = p["chamber_temper"].as<float>();
    if (ct > 1.0f) {
      st.chamberTemp    = ct;
      st.hasChamberTemp = true;
    }
  }

  if (!p["cooling_fan_speed"].isNull()) st.partFanPct = parseFanPct(p["cooling_fan_speed"]);
  if (!p["big_fan1_speed"].isNull())    st.auxFanPct  = parseFanPct(p["big_fan1_speed"]);

  // Parse AMS block if present
  JsonObjectConst ams = p["ams"];
  if (!ams.isNull()) {
    if (!ams["tray_now"].isNull()) {
      st.activeTray = ams["tray_now"].is<const char*>()
                        ? (int16_t)atoi(ams["tray_now"].as<const char*>())
                        : ams["tray_now"].as<int16_t>();
    }

    JsonArrayConst units = ams["ams"];
    if (!units.isNull() && units.size() > 0) {
      // Pick the AMS unit containing the active tray (default unit 0)
      int wantedUnit = (st.activeTray >= 0 && st.activeTray < 16) ? (st.activeTray / 4) : 0;
      JsonObjectConst chosen = units[0];
      for (JsonObjectConst u : units) {
        int uid = u["id"].is<const char*>() ? atoi(u["id"].as<const char*>()) : u["id"].as<int>();
        if (uid == wantedUnit) {
          chosen = u;
          break;
        }
      }

      st.hasAms = true;
      if (!chosen["humidity"].isNull()) {
        st.amsHumidity = chosen["humidity"].is<const char*>()
                           ? (int8_t)atoi(chosen["humidity"].as<const char*>())
                           : chosen["humidity"].as<int8_t>();
      }
      if (!chosen["temp"].isNull()) {
        st.amsTemp = chosen["temp"].is<const char*>()
                       ? (float)atof(chosen["temp"].as<const char*>())
                       : chosen["temp"].as<float>();
      }

      JsonArrayConst trays = chosen["tray"];
      if (!trays.isNull()) {
        for (int t = 0; t < MAX_AMS_TRAYS; t++) {
          st.trays[t].present = false;
        }
        for (JsonObjectConst tr : trays) {
          int tid = tr["id"].is<const char*>() ? atoi(tr["id"].as<const char*>()) : tr["id"].as<int>();
          if (tid >= 0 && tid < MAX_AMS_TRAYS) {
            const char* ttype = tr["tray_type"].is<const char*>() ? tr["tray_type"].as<const char*>() : "";
            const char* tcol  = tr["tray_color"].is<const char*>() ? tr["tray_color"].as<const char*>() : "";
            if (ttype[0] != '\0') {
              st.trays[tid].present   = true;
              st.trays[tid].colorRgb  = parseHexRgb(tcol);
              strlcpy(st.trays[tid].type, ttype, sizeof(st.trays[tid].type));
              st.trays[tid].remainPct = tr["remain"].isNull() ? -1 : tr["remain"].as<int8_t>();
            }
          }
        }
      }
    }
  }

  st.hasData      = true;
  st.lastUpdateMs = millis();
  st.lastError[0] = '\0';
}

} // anonymous namespace

// ============================================================================
//  BambuMqttManager Implementation
// ============================================================================

BambuMqttManager::BambuMqttManager() {
  _mutex = xSemaphoreCreateMutex();
  resetAllStates();
}

void BambuMqttManager::resetAllStates() {
  for (int i = 0; i < MAX_PRINTERS; i++) {
    memset(&_states[i], 0, sizeof(PrinterState));
    _states[i].stageCode   = -1;
    _states[i].amsHumidity = -1;
    _states[i].activeTray  = 255;
    strlcpy(_states[i].gcodeState, "OFFLINE", sizeof(_states[i].gcodeState));
  }
}

void BambuMqttManager::begin(const DeviceSettings* settings) {
  _settings = settings;
  if (_task == nullptr) {
    // 10KB stack on Core 0 handles mbedTLS handshake + filtered JSON comfortably
    xTaskCreatePinnedToCore(
      taskEntry,
      "bambu_mqtt",
      10240,
      this,
      1,
      &_task,
      0
    );
  }
}

void BambuMqttManager::notifyConfigChanged() {
  _configDirty = true;
}

void BambuMqttManager::setActivePrinter(int8_t index) {
  if (index >= 0 && index < MAX_PRINTERS) {
    _targetIndex = index;
  }
}

int8_t BambuMqttManager::getActivePrinter() const {
  return _targetIndex;
}

void BambuMqttManager::setFleetMode(bool enabled) {
  _fleetMode = enabled;
}

bool BambuMqttManager::isFleetMode() const {
  return _fleetMode;
}

bool BambuMqttManager::getPrinterState(uint8_t index, PrinterState& out) const {
  if (index >= MAX_PRINTERS) return false;
  if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(50)) == pdTRUE) {
    out = _states[index];
    xSemaphoreGive(_mutex);
    return true;
  }
  return false;
}

uint32_t BambuMqttManager::getUpdateCounter() const {
  return _updateCounter;
}

int8_t BambuMqttManager::getConnectedIndex() const {
  return _connectedIndex;
}

uint8_t BambuMqttManager::countEnabledPrinters() const {
  if (!_settings) return 0;
  uint8_t count = 0;
  for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
    if (_settings->printers[i].enabled &&
        _settings->printers[i].ip[0] != '\0' &&
        _settings->printers[i].serial[0] != '\0') {
      count++;
    }
  }
  return count;
}

int8_t BambuMqttManager::findNextEnabledPrinter(int8_t afterIndex) const {
  if (!_settings || _settings->printerCount == 0) return -1;
  uint8_t n = _settings->printerCount > MAX_PRINTERS ? MAX_PRINTERS : _settings->printerCount;
  for (uint8_t step = 1; step <= n; step++) {
    int8_t idx = (afterIndex + step) % n;
    if (_settings->printers[idx].enabled &&
        _settings->printers[idx].ip[0] != '\0' &&
        _settings->printers[idx].serial[0] != '\0') {
      return idx;
    }
  }
  return -1;
}

void BambuMqttManager::taskEntry(void* param) {
  static_cast<BambuMqttManager*>(param)->taskLoop();
}

void BambuMqttManager::taskLoop() {
  WiFiClientSecure tls;
  tls.setInsecure(); // Bambu Lab local brokers use self-signed TLS certificates
  tls.setTimeout(5);

  JsonDocument filter;
  buildBambuFilter(filter);

  int8_t activeIdx       = -1;
  int8_t fleetCursor     = -1;
  uint32_t lastPingMs    = 0;
  uint32_t lastRxMs      = 0;
  uint32_t connectedAtMs = 0;
  uint32_t lastPushAllMs = 0;
  bool     gotSnapInSession = false;

  auto disconnectCurrent = [&](bool markDisconnected) {
    if (tls.connected()) {
      mqttSendDisconnect(tls);
    }
    tls.stop();
    if (activeIdx >= 0 && activeIdx < MAX_PRINTERS && markDisconnected) {
      if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(50)) == pdTRUE) {
        _states[activeIdx].connected = false;
        xSemaphoreGive(_mutex);
        _updateCounter++;
      }
    }
    activeIdx = -1;
    _connectedIndex = -1;
  };

  while (true) {
    // Wait for WiFi STA connection
    if (WiFi.status() != WL_CONNECTED || !_settings || countEnabledPrinters() == 0) {
      if (activeIdx >= 0) disconnectCurrent(true);
      vTaskDelay(pdMS_TO_TICKS(500));
      continue;
    }

    if (_configDirty) {
      _configDirty = false;
      disconnectCurrent(true);
      if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(100)) == pdTRUE) {
        resetAllStates();
        xSemaphoreGive(_mutex);
        _updateCounter++;
      }
      fleetCursor = -1;
    }

    // Decide which printer we should be talking to right now
    bool fleet = _fleetMode && (countEnabledPrinters() > 1);
    int8_t desired = -1;

    if (fleet) {
      if (activeIdx < 0) {
        fleetCursor = findNextEnabledPrinter(fleetCursor);
        desired = fleetCursor;
      } else {
        desired = activeIdx;
      }
    } else {
      desired = _targetIndex;
      if (desired < 0 || desired >= _settings->printerCount || !_settings->printers[desired].enabled) {
        desired = findNextEnabledPrinter(-1);
        if (desired >= 0) _targetIndex = desired;
      }
    }

    if (desired < 0) {
      vTaskDelay(pdMS_TO_TICKS(400));
      continue;
    }

    // Switch printer if target changed
    if (activeIdx != desired && activeIdx >= 0) {
      disconnectCurrent(!fleet);
    }

    // Connect if not connected
    if (activeIdx < 0 || !tls.connected()) {
      if (activeIdx >= 0) {
        disconnectCurrent(!fleet);
      }

      // Copy printer credentials safely
      PrinterConfig pcfg = _settings->printers[desired];

      // Throttle rapid reconnect retries on the same unreachable printer
      uint32_t now = millis();
      uint32_t lastAtt = 0;
      if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(50)) == pdTRUE) {
        lastAtt = _states[desired].lastAttemptMs;
        xSemaphoreGive(_mutex);
      }
      if (!fleet && lastAtt > 0 && (now - lastAtt) < 4000) {
        vTaskDelay(pdMS_TO_TICKS(200));
        continue;
      }

      if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(50)) == pdTRUE) {
        _states[desired].lastAttemptMs = now;
        xSemaphoreGive(_mutex);
      }

      Serial.printf("[MQTT] Connecting to %s (%s:8883)...\n", pcfg.name, pcfg.ip);
      bool ok = false;
      if (tls.connect(pcfg.ip, 8883)) {
        char cid[32];
        snprintf(cid, sizeof(cid), "bambucyd_%06X", (uint32_t)(ESP.getEfuseMac() & 0xFFFFFF));
        if (mqttConnect(tls, cid, "bblp", pcfg.accessCode, 30)) {
          char subTopic[64];
          char pubTopic[64];
          snprintf(subTopic, sizeof(subTopic), "device/%s/report", pcfg.serial);
          snprintf(pubTopic, sizeof(pubTopic), "device/%s/request", pcfg.serial);
          if (mqttSubscribe(tls, subTopic, 1)) {
            mqttPublish(tls, pubTopic, "{\"pushing\":{\"sequence_id\":\"1\",\"command\":\"pushall\"}}");
            ok = true;
          }
        }
      }

      if (ok) {
        activeIdx        = desired;
        _connectedIndex  = desired;
        connectedAtMs    = millis();
        lastPingMs       = connectedAtMs;
        lastRxMs         = connectedAtMs;
        lastPushAllMs    = connectedAtMs;
        gotSnapInSession = false;

        if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(50)) == pdTRUE) {
          _states[desired].connected = true;
          _states[desired].lastError[0] = '\0';
          xSemaphoreGive(_mutex);
          _updateCounter++;
        }
        Serial.printf("[MQTT] Connected to %s!\n", pcfg.name);
      } else {
        tls.stop();
        if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(50)) == pdTRUE) {
          _states[desired].connected = false;
          strlcpy(_states[desired].lastError, "Connect failed", sizeof(_states[desired].lastError));
          xSemaphoreGive(_mutex);
          _updateCounter++;
        }
        Serial.printf("[MQTT] Failed to connect to %s (%s)\n", pcfg.name, pcfg.ip);
        vTaskDelay(pdMS_TO_TICKS(fleet ? 600 : 1200));
        continue;
      }
    }

    // Pump incoming MQTT packets
    while (tls.connected() && tls.available() > 0) {
      uint8_t hdr = 0;
      if (!readExact(tls, &hdr, 1, 2000)) {
        disconnectCurrent(!fleet);
        break;
      }

      uint32_t remLen = 0;
      if (!readVarInt(tls, remLen, 2000)) {
        disconnectCurrent(!fleet);
        break;
      }

      lastRxMs = millis();
      uint8_t pktType = hdr >> 4;
      uint8_t qos     = (hdr >> 1) & 0x03;

      if (pktType == 3 && remLen >= 2) {
        // PUBLISH packet
        uint8_t tlenBuf[2];
        if (!readExact(tls, tlenBuf, 2, 2000)) {
          disconnectCurrent(!fleet);
          break;
        }
        uint16_t tlen = ((uint16_t)tlenBuf[0] << 8) | tlenBuf[1];
        uint32_t consumed = 2;

        if (tlen > remLen - consumed || !skipBytes(tls, tlen, 2000)) {
          disconnectCurrent(!fleet);
          break;
        }
        consumed += tlen;

        if (qos > 0 && remLen >= consumed + 2) {
          uint8_t pid[2];
          if (!readExact(tls, pid, 2, 2000)) {
            disconnectCurrent(!fleet);
            break;
          }
          consumed += 2;
          if (qos == 1) {
            uint8_t puback[4] = { 0x40, 0x02, pid[0], pid[1] };
            tls.write(puback, 4);
            tls.flush();
          }
        }

        uint32_t payloadLen = remLen - consumed;
        if (payloadLen > 0) {
          LimitedTlsStream stream(tls, payloadLen, 4000);
          JsonDocument doc;
          DeserializationError err = deserializeJson(doc, stream, DeserializationOption::Filter(filter));
          stream.drain(); // Ensure MQTT stream stays strictly aligned

          if (!err && doc["print"].is<JsonObjectConst>()) {
            JsonObjectConst printObj = doc["print"].as<JsonObjectConst>();
            if (xSemaphoreTake(_mutex, pdMS_TO_TICKS(100)) == pdTRUE) {
              mergePrintReport(printObj, _states[activeIdx]);
              xSemaphoreGive(_mutex);
              _updateCounter++;
              gotSnapInSession = true;
            }
          }
        }
      } else {
        // SUBACK, PINGRESP, PUBACK, etc.
        if (remLen > 0 && !skipBytes(tls, remLen, 2000)) {
          disconnectCurrent(!fleet);
          break;
        }
      }

      // Yield briefly between packets
      vTaskDelay(1);
    }

    uint32_t now = millis();

    // In Fleet Overview mode, once we've captured a snapshot (or waited 4.5s), hop to next printer
    if (fleet && activeIdx >= 0) {
      if ((gotSnapInSession && (now - connectedAtMs) >= 1200) || (now - connectedAtMs) >= 4500) {
        disconnectCurrent(false); // Keep cached data visible in Fleet Grid
        vTaskDelay(pdMS_TO_TICKS(250));
        continue;
      }
    }

    // Keepalive PINGREQ every 15s
    if (activeIdx >= 0 && tls.connected()) {
      if (now - lastPingMs >= 15000) {
        mqttSendPing(tls);
        lastPingMs = now;
      }
      // Periodic full pushall every 3 minutes to keep all fields fresh
      if (!fleet && (now - lastPushAllMs >= 180000)) {
        char pubTopic[64];
        snprintf(pubTopic, sizeof(pubTopic), "device/%s/request", _settings->printers[activeIdx].serial);
        mqttPublish(tls, pubTopic, "{\"pushing\":{\"sequence_id\":\"2\",\"command\":\"pushall\"}}");
        lastPushAllMs = now;
      }
      // Watchdog: if silent for >40s, reconnect
      if (now - lastRxMs >= 40000) {
        Serial.println("[MQTT] Keepalive timeout, reconnecting...");
        disconnectCurrent(true);
      }
    }

    vTaskDelay(pdMS_TO_TICKS(40));
  }
}
