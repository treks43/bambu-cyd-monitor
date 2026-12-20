#include "WebPortal.h"
#include "Storage.h"
#include <WiFi.h>
#include <ArduinoJson.h>

// ============================================================================
//  Embedded Responsive Dark-Mode Web UI (PROGMEM — zero SPIFFS/FS required)
// ============================================================================
static const char INDEX_HTML[] PROGMEM = R"rawliteral(<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Bambu Monitor Setup</title>
<style>
  :root{--bg:#0d1014;--card:#161b22;--card2:#1c232d;--bd:#2b3442;--g:#00ae42;--g2:#00c84d;--txt:#f3f6fa;--mut:#8a95a5;--red:#ef4444;--amb:#f5a623;--cyn:#2ea8ff}
  *{box-sizing:border-box;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
  body{margin:0;padding:16px;background:var(--bg);color:var(--txt);max-width:760px;margin:0 auto}
  h1{margin:0 0 4px;font-size:1.35rem;display:flex;align-items:center;gap:10px}
  .dot{width:12px;height:12px;border-radius:50%;background:var(--g);display:inline-block}
  .sub{color:var(--mut);font-size:.86rem;margin-bottom:16px}
  .card{background:var(--card);border:1px solid var(--bd);border-radius:10px;padding:14px 16px;margin-bottom:14px}
  h2{margin:0 0 12px;font-size:1.02rem;color:var(--g2);display:flex;justify-content:space-between;align-items:center}
  label{display:block;font-size:.8rem;color:var(--mut);margin:8px 0 3px}
  input,select{width:100%;padding:9px 10px;border-radius:6px;border:1px solid var(--bd);background:var(--card2);color:var(--txt);font-size:.92rem}
  input:focus,select:focus{outline:none;border-color:var(--g)}
  .row{display:grid;grid-template-columns:1fr 1fr;gap:10px}
  @media(max-width:560px){.row{grid-template-columns:1fr}}
  .btn{background:var(--g);color:#08120b;border:none;border-radius:7px;padding:10px 16px;font-weight:700;font-size:.92rem;cursor:pointer}
  .btn:hover{background:var(--g2)}
  .btn-sec{background:var(--card2);color:var(--txt);border:1px solid var(--bd)}
  .btn-sec:hover{border-color:var(--cyn)}
  .btn-red{background:#3a1619;color:#fca5a5;border:1px solid #7f1d1d;padding:6px 10px;font-size:.8rem}
  .pcard{background:var(--card2);border:1px solid var(--bd);border-radius:8px;padding:12px;margin-bottom:10px}
  .phead{display:flex;justify-content:space-between;align-items:center;margin-bottom:6px}
  .badge{padding:2px 8px;border-radius:99px;font-size:.75rem;font-weight:700;background:#26303f;color:var(--txt)}
  .b-run{background:var(--g);color:#061209}.b-err{background:var(--red);color:#fff}.b-pau{background:var(--amb);color:#111}
  .tip{background:#121b26;border:1px solid #223854;border-radius:8px;padding:10px 12px;font-size:.82rem;color:#b8cbe0;line-height:1.45;margin-bottom:12px}
  .chk{display:flex;align-items:center;gap:8px;margin-top:8px;font-size:.88rem;color:var(--txt)}
  .chk input{width:auto}
  .toast{position:fixed;bottom:16px;right:16px;background:var(--g);color:#061209;padding:10px 16px;border-radius:8px;font-weight:700;display:none}
  .live-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(210px,1fr));gap:10px}
  .live-item{background:var(--card2);border:1px solid var(--bd);border-radius:8px;padding:10px}
  .bar{height:6px;background:#252d3a;border-radius:4px;overflow:hidden;margin:6px 0}
  .bar>div{height:100%;background:var(--g)}
</style>
</head>
<body>
  <h1><span class="dot"></span>Bambu Lab CYD Monitor</h1>
  <div class="sub" id="sysInfo">Loading device info...</div>

  <div class="card" id="liveCard" style="display:none">
    <h2>Live Fleet Status <button class="btn btn-sec" style="padding:5px 10px;font-size:.8rem" onclick="loadStatus()">Refresh</button></h2>
    <div class="live-grid" id="liveGrid"></div>
  </div>

  <div class="card">
    <h2>1. WiFi &amp; Clock <button class="btn btn-sec" style="padding:5px 10px;font-size:.8rem" onclick="scanWifi()">Scan WiFi</button></h2>
    <div id="scanWrap" style="display:none;margin-bottom:8px">
      <label>Nearby 2.4 GHz Networks</label>
      <select id="wifiList" onchange="if(this.value)document.getElementById('ssid').value=this.value"></select>
    </div>
    <div class="row">
      <div><label>WiFi SSID (2.4 GHz)</label><input id="ssid" placeholder="MyHomeWiFi"></div>
      <div><label>WiFi Password (leave blank to keep)</label><input id="pass" type="password" placeholder="••••••••"></div>
    </div>
    <div class="row">
      <div>
        <label>Timezone Offset (for Print Finish ETA)</label>
        <select id="tz">
          <option value="-28800">UTC-8 (PST)</option>
          <option value="-25200">UTC-7 (MST/PDT)</option>
          <option value="-21600">UTC-6 (CST/MDT)</option>
          <option value="-18000">UTC-5 (EST/CDT)</option>
          <option value="-14400">UTC-4 (EDT/AST)</option>
          <option value="0">UTC+0 (GMT/UTC)</option>
          <option value="3600">UTC+1 (CET/BST)</option>
          <option value="7200">UTC+2 (EET/CEST)</option>
          <option value="10800">UTC+3 (EEST/MSK)</option>
          <option value="19800">UTC+5:30 (IST)</option>
          <option value="28800">UTC+8 (CST/SGT)</option>
          <option value="32400">UTC+9 (JST/KST)</option>
          <option value="36000">UTC+10 (AEST)</option>
        </select>
      </div>
      <div>
        <label>Auto-Cycle Interval (seconds)</label>
        <input id="cycSec" type="number" min="10" max="120" value="20">
      </div>
    </div>
  </div>

  <div class="card">
    <h2>2. Bambu Lab Printers (up to 6) <button class="btn" style="padding:5px 12px;font-size:.82rem" onclick="addPrinter()">+ Add Printer</button></h2>
    <div class="tip">
      <strong>Where to find credentials on your Bambu printer:</strong><br>
      &bull; <b>A1 / A1 mini:</b> Settings &rarr; LAN Only Mode (shows IP &amp; 8-char Access Code) &bull; Settings &rarr; Device (Serial Number)<br>
      &bull; <b>P1P / P1S:</b> Settings &rarr; WLAN (IP &amp; Access Code) &bull; Settings &rarr; Device (Serial Number)<br>
      &bull; <b>X1C / X1E / H2D:</b> Settings &rarr; Network (IP &amp; Access Code) &bull; Settings &rarr; Device (Serial Number)<br>
      <i>Works over local MQTT port 8883 in both LAN-Only mode and normal Cloud mode.</i>
    </div>
    <div id="printers"></div>
  </div>

  <div class="card">
    <h2>3. Display &amp; Hardware Options</h2>
    <div class="row">
      <div>
        <label>Backlight Brightness (<span id="brVal">85%</span>)</label>
        <input id="bright" type="range" min="30" max="255" value="220" oninput="document.getElementById('brVal').textContent=Math.round(this.value*100/255)+'%'">
      </div>
      <div>
        <label>Screen Orientation</label>
        <select id="rot">
          <option value="1">Landscape — USB Right (1)</option>
          <option value="3">Landscape — USB Left (3)</option>
        </select>
      </div>
    </div>
    <div class="row">
      <label class="chk"><input type="checkbox" id="inv"> Invert Display Colors (fix negative ST7789 colors)</label>
      <label class="chk"><input type="checkbox" id="led" checked> Enable Onboard RGB Status LED</label>
    </div>
    <label class="chk"><input type="checkbox" id="cycle"> Auto-Cycle Through Active Printers</label>
  </div>

  <div style="display:flex;gap:10px;flex-wrap:wrap;margin-bottom:28px">
    <button class="btn" style="flex:1" onclick="saveAll()">Save Settings &amp; Apply</button>
    <button class="btn btn-sec" onclick="rebootDev()">Reboot ESP32</button>
  </div>

  <div class="toast" id="toast">Saved!</div>

<script>
let printers = [];

function toast(msg, err=false){
  const t=document.getElementById('toast');
  t.textContent=msg;
  t.style.background=err?'#ef4444':'#00ae42';
  t.style.color=err?'#fff':'#061209';
  t.style.display='block';
  setTimeout(()=>t.style.display='none',3200);
}

function renderPrinters(){
  const wrap=document.getElementById('printers');
  if(!printers.length){
    wrap.innerHTML='<div style="color:var(--mut);font-size:.88rem;padding:8px 0">No printers configured yet. Click "+ Add Printer" above.</div>';
    return;
  }
  wrap.innerHTML=printers.map((p,i)=>`
    <div class="pcard">
      <div class="phead">
        <label class="chk" style="margin:0"><input type="checkbox" ${p.enabled?'checked':''} onchange="printers[${i}].enabled=this.checked"> <strong>Printer ${i+1}</strong></label>
        <button class="btn btn-red" onclick="removePrinter(${i})">Remove</button>
      </div>
      <div class="row">
        <div><label>Display Name</label><input value="${esc(p.name)}" oninput="printers[${i}].name=this.value" placeholder="e.g. X1C / A1 Mini"></div>
        <div><label>Local IP Address</label><input value="${esc(p.ip)}" oninput="printers[${i}].ip=this.value" placeholder="192.168.1.50"></div>
      </div>
      <div class="row">
        <div><label>Serial Number (SN)</label><input value="${esc(p.serial)}" oninput="printers[${i}].serial=this.value.trim().toUpperCase()" placeholder="01P00A123456789"></div>
        <div><label>LAN Access Code (8 chars)</label><input value="${esc(p.accessCode)}" oninput="printers[${i}].accessCode=this.value.trim()" placeholder="12345678"></div>
      </div>
    </div>
  `).join('');
}

function esc(s){return (s||'').replace(/&/g,'&amp;').replace(/"/g,'&quot;').replace(/</g,'&lt;');}

function addPrinter(){
  if(printers.length>=6){toast('Maximum 6 printers supported',true);return;}
  printers.push({enabled:true,name:'Bambu '+(printers.length+1),ip:'',serial:'',accessCode:''});
  renderPrinters();
}

function removePrinter(i){
  printers.splice(i,1);
  renderPrinters();
}

async function scanWifi(){
  toast('Scanning WiFi...');
  try{
    const r=await fetch('/api/scan');
    const nets=await r.json();
    const sel=document.getElementById('wifiList');
    sel.innerHTML='<option value="">-- Select a WiFi network --</option>'+
      nets.map(n=>`<option value="${esc(n.ssid)}">${esc(n.ssid)} (${n.rssi} dBm)</option>`).join('');
    document.getElementById('scanWrap').style.display='block';
  }catch(e){toast('WiFi scan failed',true);}
}

async function loadConfig(){
  const r=await fetch('/api/config');
  const d=await r.json();
  document.getElementById('ssid').value=d.ssid||'';
  document.getElementById('tz').value=String(d.tz||0);
  document.getElementById('bright').value=d.brightness||220;
  document.getElementById('brVal').textContent=Math.round((d.brightness||220)*100/255)+'%';
  document.getElementById('rot').value=String(d.rotation||1);
  document.getElementById('inv').checked=!!d.invert;
  document.getElementById('led').checked=!!d.led;
  document.getElementById('cycle').checked=!!d.autoCycle;
  document.getElementById('cycSec').value=d.cycleSeconds||20;
  printers=d.printers||[];
  renderPrinters();
}

async function loadStatus(){
  try{
    const r=await fetch('/api/status');
    const d=await r.json();
    document.getElementById('sysInfo').textContent=
      `Mode: ${d.mode} • IP: ${d.ip} • Free RAM: ${Math.round(d.heap/1024)} KB • Firmware v${d.version}`;
    if(d.printers && d.printers.length){
      document.getElementById('liveCard').style.display='block';
      document.getElementById('liveGrid').innerHTML=d.printers.map(p=>{
        const cls=p.state==='RUNNING'?'b-run':(p.state==='FAILED'||p.error?'b-err':(p.state==='PAUSE'?'b-pau':''));
        return `<div class="live-item">
          <div style="display:flex;justify-content:space-between;align-items:center">
            <strong>${esc(p.name)}</strong><span class="badge ${cls}">${esc(p.state)}</span>
          </div>
          <div style="font-size:.8rem;color:var(--mut);margin-top:4px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(p.job||'Idle')}</div>
          <div class="bar"><div style="width:${p.progress}%"></div></div>
          <div style="font-size:.82rem;display:flex;justify-content:space-between">
            <span>${p.progress}% (${p.layer}/${p.totalLayers})</span>
            <span>N:${p.noz}° B:${p.bed}°</span>
          </div>
        </div>`;
      }).join('');
    }
  }catch(e){}
}

async function saveAll(){
  const payload={
    ssid:document.getElementById('ssid').value.trim(),
    pass:document.getElementById('pass').value,
    tz:parseInt(document.getElementById('tz').value,10)||0,
    brightness:parseInt(document.getElementById('bright').value,10)||220,
    rotation:parseInt(document.getElementById('rot').value,10)||1,
    invert:document.getElementById('inv').checked,
    led:document.getElementById('led').checked,
    autoCycle:document.getElementById('cycle').checked,
    cycleSeconds:parseInt(document.getElementById('cycSec').value,10)||20,
    printers:printers
  };
  try{
    const r=await fetch('/api/save',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(payload)});
    const res=await r.json();
    if(res.reboot){toast('Saved! Rebooting to join WiFi...');}
    else{toast('Saved & applied!');setTimeout(loadStatus,1200);}
  }catch(e){toast('Save failed',true);}
}

async function rebootDev(){
  if(!confirm('Reboot ESP32 now?'))return;
  await fetch('/api/reboot',{method:'POST'});
  toast('Rebooting...');
}

loadConfig();
loadStatus();
setInterval(loadStatus, 5000);
</script>
</body>
</html>
)rawliteral";

// ============================================================================
//  WebPortal Implementation
// ============================================================================

void WebPortal::begin(DeviceSettings* settings, BambuMqttManager* mqtt, bool apMode, SettingsChangedCb cb) {
  _settings = settings;
  _mqtt     = mqtt;
  _apMode   = apMode;
  _onChange = cb;

  if (_apMode) {
    _dns.setErrorReplyCode(DNSReplyCode::NoError);
    _dns.start(53, "*", WiFi.softAPIP());
  }

  _server.on("/", HTTP_GET, [this]() { handleRoot(); });
  _server.on("/api/config", HTTP_GET, [this]() { handleGetConfig(); });
  _server.on("/api/status", HTTP_GET, [this]() { handleGetStatus(); });
  _server.on("/api/scan", HTTP_GET, [this]() { handleWifiScan(); });
  _server.on("/api/save", HTTP_POST, [this]() { handleSave(); });
  _server.on("/api/reboot", HTTP_POST, [this]() { handleReboot(); });

  // Captive portal probes for Android, iOS, Windows
  _server.on("/generate_204", HTTP_GET, [this]() { handleRoot(); });
  _server.on("/hotspot-detect.html", HTTP_GET, [this]() { handleRoot(); });
  _server.on("/fwlink", HTTP_GET, [this]() { handleRoot(); });
  _server.onNotFound([this]() { handleNotFound(); });

  _server.begin();
  _running = true;
  Serial.println("[WEB] HTTP server started on port 80");
}

void WebPortal::handleClient() {
  if (!_running) return;
  if (_apMode) _dns.processNextRequest();
  _server.handleClient();
}

void WebPortal::stop() {
  if (!_running) return;
  if (_apMode) _dns.stop();
  _server.stop();
  _running = false;
}

void WebPortal::handleRoot() {
  _server.send_P(200, "text/html", INDEX_HTML);
}

void WebPortal::handleNotFound() {
  if (_apMode) {
    _server.sendHeader("Location", String("http://") + WiFi.softAPIP().toString() + "/", true);
    _server.send(302, "text/plain", "");
  } else {
    _server.send(404, "text/plain", "Not Found");
  }
}

void WebPortal::handleGetConfig() {
  JsonDocument doc;
  doc["ssid"]         = _settings->wifiSsid;
  doc["tz"]           = _settings->tzOffsetSec;
  doc["brightness"]   = _settings->brightness;
  doc["rotation"]     = _settings->rotation;
  doc["invert"]       = _settings->invertColors;
  doc["led"]          = _settings->rgbLedEnabled;
  doc["autoCycle"]    = _settings->autoCycle;
  doc["cycleSeconds"] = _settings->cycleSeconds;

  JsonArray arr = doc["printers"].to<JsonArray>();
  for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
    JsonObject p = arr.add<JsonObject>();
    p["enabled"]    = _settings->printers[i].enabled;
    p["name"]       = _settings->printers[i].name;
    p["ip"]         = _settings->printers[i].ip;
    p["serial"]     = _settings->printers[i].serial;
    p["accessCode"] = _settings->printers[i].accessCode;
  }

  String out;
  serializeJson(doc, out);
  _server.send(200, "application/json", out);
}

void WebPortal::handleGetStatus() {
  JsonDocument doc;
  doc["version"] = APP_VERSION;
  doc["mode"]    = _apMode ? "AP Setup" : "WiFi STA";
  doc["ip"]      = _apMode ? WiFi.softAPIP().toString() : WiFi.localIP().toString();
  doc["heap"]    = ESP.getFreeHeap();
  doc["rssi"]    = _apMode ? 0 : WiFi.RSSI();

  JsonArray arr = doc["printers"].to<JsonArray>();
  for (uint8_t i = 0; i < _settings->printerCount && i < MAX_PRINTERS; i++) {
    PrinterState st;
    if (_mqtt) _mqtt->getPrinterState(i, st);
    JsonObject p = arr.add<JsonObject>();
    p["name"]        = _settings->printers[i].name;
    p["connected"]   = st.connected;
    p["state"]       = st.hasData ? st.gcodeState : "OFFLINE";
    p["job"]         = st.subtaskName;
    p["progress"]    = st.progressPct;
    p["remaining"]   = st.remainingMin;
    p["layer"]       = st.layerNum;
    p["totalLayers"] = st.totalLayers;
    p["noz"]         = (int)roundf(st.nozzleTemp);
    p["bed"]         = (int)roundf(st.bedTemp);
    p["error"]       = st.printError;
  }

  String out;
  serializeJson(doc, out);
  _server.send(200, "application/json", out);
}

void WebPortal::handleWifiScan() {
  int n = WiFi.scanNetworks();
  JsonDocument doc;
  JsonArray arr = doc.to<JsonArray>();
  for (int i = 0; i < n && i < 20; i++) {
    String s = WiFi.SSID(i);
    if (s.length() == 0) continue;
    JsonObject obj = arr.add<JsonObject>();
    obj["ssid"] = s;
    obj["rssi"] = WiFi.RSSI(i);
  }
  WiFi.scanDelete();

  String out;
  serializeJson(doc, out);
  _server.send(200, "application/json", out);
}

void WebPortal::handleSave() {
  if (!_server.hasArg("plain")) {
    _server.send(400, "application/json", "{\"error\":\"Missing body\"}");
    return;
  }

  JsonDocument doc;
  DeserializationError err = deserializeJson(doc, _server.arg("plain"));
  if (err) {
    _server.send(400, "application/json", "{\"error\":\"Invalid JSON\"}");
    return;
  }

  bool wifiChanged = false;
  const char* newSsid = doc["ssid"] | "";
  const char* newPass = doc["pass"] | "";

  if (strcmp(newSsid, _settings->wifiSsid) != 0) {
    strlcpy(_settings->wifiSsid, newSsid, sizeof(_settings->wifiSsid));
    wifiChanged = true;
  }
  if (newPass[0] != '\0' && strcmp(newPass, _settings->wifiPass) != 0) {
    strlcpy(_settings->wifiPass, newPass, sizeof(_settings->wifiPass));
    wifiChanged = true;
  }

  _settings->tzOffsetSec   = doc["tz"] | _settings->tzOffsetSec;
  _settings->brightness    = constrain((int)(doc["brightness"] | _settings->brightness), 20, 255);
  uint8_t rot              = doc["rotation"] | _settings->rotation;
  _settings->rotation      = (rot == 3) ? 3 : 1;
  _settings->invertColors  = doc["invert"] | _settings->invertColors;
  _settings->rgbLedEnabled = doc["led"] | _settings->rgbLedEnabled;
  _settings->autoCycle     = doc["autoCycle"] | _settings->autoCycle;
  _settings->cycleSeconds  = constrain((int)(doc["cycleSeconds"] | _settings->cycleSeconds), 10, 120);

  if (doc["printers"].is<JsonArray>()) {
    JsonArray arr = doc["printers"].as<JsonArray>();
    uint8_t count = 0;
    for (JsonObject p : arr) {
      if (count >= MAX_PRINTERS) break;
      PrinterConfig& dst = _settings->printers[count];
      memset(&dst, 0, sizeof(dst));
      dst.enabled = p["enabled"] | true;
      strlcpy(dst.name,       p["name"] | "",       sizeof(dst.name));
      strlcpy(dst.ip,         p["ip"] | "",         sizeof(dst.ip));
      strlcpy(dst.serial,     p["serial"] | "",     sizeof(dst.serial));
      strlcpy(dst.accessCode, p["accessCode"] | "", sizeof(dst.accessCode));
      if (dst.name[0] == '\0') snprintf(dst.name, sizeof(dst.name), "Bambu %u", count + 1);
      count++;
    }
    _settings->printerCount = count;
  }

  Storage::save(*_settings);

  bool willReboot = wifiChanged || (_apMode && _settings->wifiSsid[0] != '\0');
  String resp = String("{\"ok\":true,\"reboot\":") + (willReboot ? "true" : "false") + "}";
  _server.send(200, "application/json", resp);

  if (_onChange) {
    _onChange(willReboot);
  }
}

void WebPortal::handleReboot() {
  _server.send(200, "application/json", "{\"ok\":true}");
  delay(400);
  ESP.restart();
}
