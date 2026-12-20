# Contributing to BambuCYDMonitor

Thanks for helping improve **BambuCYDMonitor** for the Bambu Lab & ESP32 maker community!

## Ways You Can Help

- **Hardware Variants**: Add board profiles for other CYD / ESP32 displays (e.g., ILI9341 1-USB CYD, 3.2"/3.5" CYD, ESP32-S3 capacitive touch boards) in `BambuCYDMonitor/DisplayDriver.h`.
- **Printer & AMS Features**: Expand telemetry support (multi-AMS unit selector, H2D dual-nozzle readouts, Bambu Cloud MQTT fallback, HMS error code descriptions).
- **UI & Polish**: Improve themes, fonts, sleep/dimming schedules (using the onboard LDR on GPIO 34), or 3D-printable desk stand enclosures.
- **Bug Reports & Testing**: Test on different Bambu printer models (A1, A1 mini, P1P, P1S, X1C, X1E, H2D) and report issues with your serial monitor logs.

## Development Setup

### Arduino IDE
1. Install **esp32 by Espressif Systems** (`3.3.x` recommended).
2. Install **LovyanGFX** and **ArduinoJson** (`7.x`) from Library Manager.
3. Open `BambuCYDMonitor/BambuCYDMonitor.ino`.
4. Board settings:
   - Board: **ESP32 Dev Module**
   - Flash Mode: **DIO**
   - Partition Scheme: **Huge APP (3MB No OTA/1MB SPIFFS)**

### PlatformIO
```bash
pio run
pio run --target upload
pio device monitor
```

## Pull Request Guidelines

1. Fork the repository and create a feature branch (`git checkout -b feat/my-feature`).
2. Keep changes modular and test compilation cleanly (GitHub Actions CI will also verify your PR automatically).
3. **Never commit personal WiFi credentials, IP addresses, Serial Numbers, or Bambu LAN Access Codes.**
4. Include a clear description of your change and (for UI changes) a photo of the screen if possible.
