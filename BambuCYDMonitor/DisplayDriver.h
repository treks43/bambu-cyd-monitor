#pragma once

#define LGFX_USE_V1
#include <LovyanGFX.hpp>

// ============================================================================
//  Heemol / ESP32-2432S028R (2.8" CYD) LovyanGFX Hardware Configuration
//  Display: ST7789 240x320 on HSPI (SPI2_HOST)
//  Touch:   XPT2046 Resistive on VSPI (SPI3_HOST)
//  Backlight: PWM on GPIO 21
//
//  Uncomment the line below ONLY if your board variant uses an ILI9341 panel:
//  #define USE_ILI9341_PANEL
// ============================================================================

class LGFX_CYD : public lgfx::LGFX_Device {
#ifdef USE_ILI9341_PANEL
  lgfx::Panel_ILI9341 _panel_instance;
#else
  lgfx::Panel_ST7789  _panel_instance;
#endif
  lgfx::Bus_SPI       _bus_instance;
  lgfx::Light_PWM     _light_instance;
  lgfx::Touch_XPT2046 _touch_instance;

public:
  LGFX_CYD() {
    // 1. Display SPI Bus (HSPI / SPI2)
    {
      auto cfg = _bus_instance.config();
      cfg.spi_host    = SPI2_HOST;
      cfg.spi_mode    = 0;
      cfg.freq_write  = 40000000;   // 40 MHz
      cfg.freq_read   = 16000000;
      cfg.spi_3wire   = false;
      cfg.use_lock    = true;
      cfg.dma_channel = SPI_DMA_CH_AUTO;
      cfg.pin_sclk    = 14;
      cfg.pin_mosi    = 13;
      cfg.pin_miso    = 12;
      cfg.pin_dc      = 2;
      _bus_instance.config(cfg);
      _panel_instance.setBus(&_bus_instance);
    }

    // 2. Display Panel (ST7789 240x320)
    {
      auto cfg = _panel_instance.config();
      cfg.pin_cs           = 15;
      cfg.pin_rst          = -1;
      cfg.pin_busy         = -1;
      cfg.panel_width      = 240;
      cfg.panel_height     = 320;
      cfg.memory_width     = 240;
      cfg.memory_height    = 320;
      cfg.offset_x         = 0;
      cfg.offset_y         = 0;
      cfg.offset_rotation  = 0;
      cfg.dummy_read_pixel = 8;
      cfg.dummy_read_bits  = 1;
      cfg.readable         = true;
      cfg.invert           = false;  // Toggled live via settings (invertDisplay)
      cfg.rgb_order        = false;  // BGR/RGB; ST7789 CYD typically uses false (RGB)
      cfg.dlen_16bit       = false;
      cfg.bus_shared       = false;
      _panel_instance.config(cfg);
    }

    // 3. Backlight PWM (GPIO 21)
    {
      auto cfg = _light_instance.config();
      cfg.pin_bl      = 21;
      cfg.invert      = false;
      cfg.freq        = 44100;
      cfg.pwm_channel = 7;
      _light_instance.config(cfg);
      _panel_instance.setLight(&_light_instance);
    }

    // 4. Resistive Touch Controller (XPT2046 on independent VSPI / SPI3 pins)
    {
      auto cfg = _touch_instance.config();
      cfg.x_min           = 200;
      cfg.x_max           = 3900;
      cfg.y_min           = 240;
      cfg.y_max           = 3850;
      cfg.pin_int         = 36;     // T_IRQ
      cfg.bus_shared      = false;
      cfg.offset_rotation = 0;
      cfg.spi_host        = SPI3_HOST;
      cfg.freq            = 2500000;
      cfg.pin_sclk        = 25;     // T_CLK
      cfg.pin_mosi        = 32;     // T_DIN
      cfg.pin_miso        = 39;     // T_DO
      cfg.pin_cs          = 33;     // T_CS
      _touch_instance.config(cfg);
      _panel_instance.setTouch(&_touch_instance);
    }

    setPanel(&_panel_instance);
  }
};
