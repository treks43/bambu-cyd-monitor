# BambuCYDMonitor

[![Build ESP32 Firmware](https://github.com/treks43/bambu-cyd-monitor/actions/workflows/build.yml/badge.svg)](https://github.com/treks43/bambu-cyd-monitor/actions/workflows/build.yml)
[![Latest Release](https://img.shields.io/github/v/release/treks43/bambu-cyd-monitor?color=00AE42)](https://github.com/treks43/bambu-cyd-monitor/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-00AE42.svg)](LICENSE)
[![Platform: ESP32](https://img.shields.io/badge/Platform-ESP32-blue.svg)](https://www.espressif.com/)
[![Display: ST7789 / ILI9341](https://img.shields.io/badge/Display-2.8%22%20CYD%20ST7789%20%2F%20ILI9341-orange.svg)](BambuCYDMonitor/DisplayDriver.h)
[![Framework: Arduino & PlatformIO](https://img.shields.io/badge/Framework-Arduino%20%7C%20PlatformIO-00979D.svg)](platformio.ini)

An open-source, standalone touchscreen desk monitor for **Bambu Lab 3D printers** (A1, A1 mini, P1P, P1S, X1C, X1E, H2D) built for the popular **2.8" ESP32 "Cheap Yellow Display" (ESP32-2432S028R / Heemol ST7789 CYD)**.

No Raspberry Pi, no Home Assistant server, and no hardcoded WiFi credentials required — flash once, configure your WiFi & printers from your phone's browser, and place it on your desk.

---

## Features

- **Monitor up to 6 Bambu Lab Printers** directly over local TLS MQTT (port `8883`) using zero-copy streaming JSON filtering (parses large 20 KB+ AMS `pushall` packets without running out of ESP32 RAM).
- **Live Detail Dashboard (320×240 Dark Theme)**:
  - Smooth circular progress ring (`%`), remaining print time (`1h 42m`), and NTP-synced finish **ETA clock**
  - Job / model name, current layer (`Layer 142 / 310`), human-readable stage (`Auto Bed Leveling`, `Heating Hotend`, `Changing Filament`, `Cleaning Nozzle`, etc.), and speed profile (`SILENT`, `STD`, `SPORT`, `LUDIC`)
  - Live **Nozzle** & **Heatbed** current/target temperatures with heating bars, **Part / Aux Fan %**, and **Chamber Temp** (when supported)
  - **AMS Filament Strip**: live spool RGB colors, filament types (`PLA`, `PETG`, `ABS`, ...), active tray highlight, and AMS humidity indicator
  - Priority red **Printer Error alert banner** when `print_error` is non-zero
- **2×2 Fleet Overview Grid**: view up to 4 printers at once (paginated for 5–6) and tap any printer card to open its real-time detail view.
- **Built-in WiFi Captive Portal & Web Config UI**:
  - Boots into **`BambuMonitor-Setup`** (`http://192.168.4.1`) on first run
  - Accessible anytime on your LAN at **`http://bambumonitor.local`** (or the IP shown in Settings)
  - Includes a live WiFi scanner, printer manager, and browser fleet status view
- **On-Screen Hardware Controls** (persisted in ESP32 NVS flash):
  - 1-tap **Invert Colors** toggle (fixes ST7789 batch color inversion without recompiling)
  - 1-tap **Flip 180°** (USB port on right or left)
  - **Backlight brightness**, **Auto-Cycle**, **RGB Status LED** toggle, and interactive **4-Corner Touch Calibration**
- **Onboard RGB Status LED**: Green = Printing, Blue = Idle, Cyan = Preparing, Blinking Yellow = Paused, Blinking Green = Done, Blinking Red = Error.

---

## Architecture

```mermaid
flowchart LR
  subgraph ESP32["ESP32-2432S028R (2.8&quot; CYD)"]
    Core0["Core 0: BambuMqttManager\n(TLS 8883 + Streaming ArduinoJson Filter)"]
    Core1["Core 1: UiManager (LovyanGFX)\n+ WebPortal (:80 / Captive Portal)"]
    NVS[("NVS Flash\n(Preferences)")]
    Core0 <-->|Mutex State| Core1
    Core1 <--> NVS
  end

  Phone["Phone / PC Browser\nhttp://bambumonitor.local"] <-->|HTTP / JSON| Core1
  Core0 <-->|Local MQTTS :8883\nuser: bblp| P1["Bambu Printer 1..6\n(A1 / P1 / X1 / H2D)"]
```

---

## Supported Hardware & Pinout

Designed for the **ESP32-2432S028R** ("Cheap Yellow Display" / CYD), including the **Heemol 2.8" ST7789** 2-USB variant. Boards with an **ILI9341** panel are also supported by uncommenting `#define USE_ILI9341_PANEL` in [BambuCYDMonitor/DisplayDriver.h](BambuCYDMonitor/DisplayDriver.h).

| Peripheral | Signal | ESP32 GPIO |
| :--- | :--- | :--- |
| **ST7789 / ILI9341 TFT** (`SPI2_HOST`) | `SCLK` / `MOSI` / `MISO` | `14` / `13` / `12` |
| **ST7789 / ILI9341 TFT** | `CS` / `DC` / `BL` (PWM) | `15` / `2` / `21` |
| **XPT2046 Touch** (`SPI3_HOST`) | `CLK` / `DIN` / `DO` / `CS` / `IRQ` | `25` / `32` / `39` / `33` / `36` |
| **Onboard RGB LED** (Active-LOW) | `Red` / `Green` / `Blue` | `4` / `16` / `17` |

---

## Installation & Flashing

### Option 1: Arduino IDE (Recommended)

1. **Install ESP32 Board Support**:
   - Open **Arduino IDE → File → Preferences**.
   - Add to **Additional Boards Manager URLs**:
     ```text
     https://espressif.github.io/arduino-esp32/package_esp32_index.json
     ```
   - Open **Tools → Board → Boards Manager**, search `esp32`, and install **esp32 by Espressif Systems** version **3.x** (e.g. `3.3.13`).  
     *(Note: `esp32@4.0.0` currently has a breaking DAC header change affecting `LovyanGFX@1.2.21`.)*
2. **Install 2 Libraries** (**Tools → Manage Libraries**):
   - **`LovyanGFX`** (by *lovyan03*) — *no `User_Setup.h` edits needed!*
   - **`ArduinoJson`** (by *Benoit Blanchon*, version **7.x**)
3. **Configure & Upload**:
   - Open `BambuCYDMonitor/BambuCYDMonitor.ino`.
   - Select **Tools → Board → ESP32 Arduino → ESP32 Dev Module**.
   - Select **Tools → Flash Mode → DIO** *(required for DIO flash chips on many CYD/Heemol boards)*.
   - Select **Tools → Partition Scheme → Huge APP (3MB No OTA/1MB SPIFFS)**.
   - Select your board's **Port** (CH340 or CP2102 USB-Serial) and click **Upload**.

### Option 2: PlatformIO

```bash
git clone https://github.com/treks43/bambu-cyd-monitor.git
cd bambu-cyd-monitor
pio run --target upload
```

### Option 3: Flash Prebuilt Binaries (No Compilation Needed)

Download the precompiled `.bin` files from the [Releases](https://github.com/treks43/bambu-cyd-monitor/releases) page (or latest [Actions](https://github.com/treks43/bambu-cyd-monitor/actions) build for ST7789 / ILI9341) and flash with `esptool`:

```bash
esptool --chip esp32 --baud 460800 write-flash --flash-mode dio \
  0x1000  BambuCYDMonitor.ino.bootloader.bin \
  0x8000  BambuCYDMonitor.ino.partitions.bin \
  0x10000 BambuCYDMonitor.ino.bin
```

---

## First-Time Setup

1. Power on the board — it starts a WiFi hotspot named **`BambuMonitor-Setup`**.
2. Connect your phone or PC to **`BambuMonitor-Setup`** and open **`http://192.168.4.1`** (most phones open the captive portal automatically).
3. Enter your **2.4 GHz WiFi** credentials, select your **Timezone** (for accurate print finish ETA), and click **+ Add Printer**:
   - **Display Name**: e.g. `X1C`, `P1S`, `A1 Mini`
   - **Local IP Address**: your printer's LAN IP *(tip: assign a static DHCP lease in your router)*
   - **Serial Number (SN)**: found on the printer under *Settings → Device*
   - **LAN Access Code (8 chars)**: found on the printer under *Settings → Network / WLAN / LAN Only Mode*
4. Click **Save Settings & Apply**. The board will reboot, connect to your WiFi, and begin showing live printer telemetry!

> **Keeping Bambu Handy Remote Access Working:**  
> Read your printer's IP address and Access Code from its network menu, and try **leaving "LAN-Only Mode" turned OFF** first. On most printers, read-only local MQTT on port `8883` stays accessible on your home WiFi while keeping Bambu Handy cloud access active. Turning LAN-Only Mode ON disconnects the printer from Bambu Cloud (which disables remote access in Bambu Handy).

---

## Troubleshooting

| Symptom | Solution |
| :--- | :--- |
| **Boot loop with `Failed to set QIE bit`** | Re-flash with **Flash Mode = DIO** (`FlashMode=dio`). |
| **Colors look inverted (like a photo negative)** | Tap **Invert RGB** on the Setup screen or **Gear → Invert Colors**. |
| **Touch taps are mirrored or offset** | Tap **Cal Touch** (or **Gear → Touchscreen → Calibrate...**) and tap the 4 corner targets. |
| **Screen stays completely white/blank** | Your CYD batch likely uses an ILI9341 driver. Uncomment `#define USE_ILI9341_PANEL` in `BambuCYDMonitor/DisplayDriver.h` and re-upload. |
| **Printer stays `OFFLINE`** | Confirm the ESP32 and printer are on the same 2.4 GHz subnet (no AP/client isolation), verify the uppercase **Serial Number** and exact **8-char Access Code**, and check if your printer firmware requires LAN-Only Mode for local port `8883`. |
| **Need to change WiFi later** | Tap **Gear → Reset WiFi** twice, or **hold your finger on the screen while powering on** to force `BambuMonitor-Setup` AP mode. |

---

## 3D-Printable Under-Monitor Desk Stand (`case/`)

A polished **Bambu X1/P1-inspired, 100% hardware-free & support-free** 2-piece angled desk console sized for the **Heemol / ESP32-2432S028R (2.8" 2-USB CYD)** is included in [`case/`](case/):

![Under-Monitor Desk Stand 4-View Preview](case/preview_4view.png)

- **Zero Extra Parts Required:** **No screws, no heat-set inserts, no glue, and no rubber feet required.** Your CYD board drops onto 4 integrated printed alignment pins (`78 × 42 mm`, snug `2.95 mm` tapered fit), built-in vertical backing columns gently clamp the PCB against the standoffs, and the pure minimalist flush front bezel clicks into the body with 4 positive-click compliant snap latches (plus a discreet bottom fingernail pry-notch for easy opening).
- **Bambu-Style Chamfered Tech Console (v4.0):** Compact `98.0 × 54.0 × 61.9 mm` shell (`2.2 mm` walls + completely solid `1.8 mm` closed desk floor) featuring continuous `45°` beveled perimeter chamfers (front bezel rim, top crest, rear build-plate chamfer, and bottom desk shadow-gap), smooth `R = 5.4 mm` rounded corners, a **100% clean flush front faceplate**, a chamfered right-side USB-C / Micro-USB / MicroSD IO recess aligned to the `58°` PCB plane (clears chunky `14 × 9 mm` USB-C plug boots), a 7-slot vertical rear cooling & RGB-LED glow louver grill, and a discreet centered rear cable exit slot.
- **True Zero-Support Print Orientation (Verified 0 Printable Overhangs > 46°):**
  - [`case/bambu_cyd_front_bezel.stl`](case/bambu_cyd_front_bezel.stl) — **Part 1: Flush Front Bezel** (`7.4 cm³`; prints flat face-down on `Z = 0`, max overhang `42.5°`; holds the CYD PCB snugly on 4× `2.95 mm` tapered pins)
  - [`case/bambu_cyd_desk_base.stl`](case/bambu_cyd_desk_base.stl) — **Part 2: Chamfered Console Body** (`54.0 cm³`; pre-oriented **flat on its `80°` rear wall at `Z = 0`**, max overhang `45.95°` — **no supports needed!**)
  - [`case/bambu_cyd_stand_assembly.stl`](case/bambu_cyd_stand_assembly.stl) — Assembled upright 3D preview only *(do not print this file)*
  - [`case/bambu_cyd_desk_stand.scad`](case/bambu_cyd_desk_stand.scad) — Parametric OpenSCAD source (includes automated `collision_check` & `snap_engagement_check` modes)
- **Recommended Bambu Studio Settings:** `0.20 mm` layer height, `2–3` wall loops, `12–15%` gyroid infill, **Supports: OFF**, PLA or PETG (~36 g total). Do not re-orient the two print STLs — they are already placed on their optimal zero-support faces!

---

## Project Structure

```text
bambu-cyd-monitor/
├── BambuCYDMonitor/
│   ├── BambuCYDMonitor.ino   # Main sketch (WiFi, mDNS, NTP, main loop)
│   ├── Config.h              # Data structs, pins, Bambu stage/speed tables
│   ├── Storage.h / .cpp      # ESP32 NVS (Preferences) persistence
│   ├── DisplayDriver.h       # LovyanGFX ST7789/ILI9341 + XPT2046 config
│   ├── StatusLed.h           # Onboard active-LOW RGB status LED controller
│   ├── BambuMqtt.h / .cpp    # Core-0 TLS MQTT 3.1.1 + streaming JSON filter
│   ├── UiManager.h / .cpp    # 320x240 Detail, Fleet Grid, Settings & Cal UI
│   └── WebPortal.h / .cpp    # Captive portal + responsive dark Web UI
├── .github/workflows/        # Automated CI builds (ST7789 & ILI9341)
├── platformio.ini            # PlatformIO build configuration
├── CONTRIBUTING.md           # Contribution & PR guide
└── LICENSE                   # MIT License
```

## Contributing & License

Pull requests, bug reports, and new display board profiles are very welcome — see [CONTRIBUTING.md](CONTRIBUTING.md).  
Released under the [MIT License](LICENSE).
