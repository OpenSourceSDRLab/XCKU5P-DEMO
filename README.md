<p><a href="https://www.opensourcesdrlab.com"><img src="images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# XCKU5P-DEMO

Schematic, board drawings and Vivado 2024.1 example designs for the **OpenSourceSDRLab XCKU5P-DEMO**, an AMD Kintex UltraScale+ XCKU5P development board with PCIe x4, QSFP, FMC HPC, HDMI, Gigabit Ethernet and DDR4.

<p align="center">
  <img src="images/XCKU5P-DEMO-main.jpg" alt="XCKU5P-DEMO board" width="60%">
</p>

## About the board

- FPGA: AMD **Kintex UltraScale+ XCKU5P** (FFVB676 package; the example projects target `xcku5p-ffvb676-2-i`)
- Memory: 1 GB DDR4, 32-bit (two MT40A256M16GE-075E)
- Configuration flash: MT25QU128 Quad-SPI
- High-speed I/O (GTY): PCIe x4 edge connector, QSFP cage, eight lanes on the FMC **HPC** connector
- Video and network: HDMI output, 10/100/1000 Ethernet (RTL8211EG)
- Debug: one USB Type-C port carrying JTAG (FT232H) and two UARTs (CP2105)
- Expansion and sensors: four 2x6 PMOD-style headers, microSD slot, MS5611 barometric sensor, DS18B20 header, 4-wire fan header, buzzer, I2C EEPROMs
- User I/O: eight LEDs, four push buttons, 4-way DIP switch
- Clocks: 50 MHz, 100 MHz differential, 156.25 MHz GTY reference

## Quick start

1. Install Vivado 2024.1 and connect the USB Type-C port to your PC.
2. Power the board with 12 V and switch it on.
3. Download the prebuilt files from the [Releases](../../releases) page and program `01_led_blink/led_shift.bit` with the Vivado Hardware Manager. The eight LEDs light one after another.

The full steps are in the **[Quick Start Guide](docs/Quick-Start-Guide.md)** ([PDF](docs/Quick-Start-Guide.pdf)).

## Repository layout

| Path | Contents |
|---|---|
| `hardware/` | Board schematic (PDF) and top/bottom board drawings (DXF) |
| `vivado/01_led_blink` … `vivado/13_ms5611` | Vivado 2024.1 example projects (sources, constraints, IP settings) |
| `vivado/ip_repo/` | Custom AXI IP used by projects 12 and 13 |
| `vivado/*/host/` | Windows host test programs for projects 12 and 13 |
| `docs/` | Quick Start Guide (Markdown and PDF) |
| `images/` | Product photo |

In `08_sd_card`, the SD card SPI driver modules (`sd_card_top.v`, `sd_card_cmd.v`, `sd_card_sec_read_write.v`, `spi_master.v`) are third-party code and are not included in this repository; supply your own implementation when rebuilding from source, or use the prebuilt bitstream in Releases directly.

## Downloads (Releases)

| File | Contents |
|---|---|
| `XCKU5P-DEMO_prebuilt_Vivado2024.1.zip` | Prebuilt bitstreams for all 13 examples, with flash images (`.bin`) and debug probe files (`.ltx`) where available |
| `SHA256SUMS.txt` | SHA-256 checksum of the file above |

Check a download with `shasum -a 256 -c SHA256SUMS.txt` (macOS / Linux) or `certutil -hashfile <file> SHA256` (Windows).

## Licence

Files created by OpenSourceSDRLab are released under the [Apache License 2.0](LICENSE). Parts of the example designs come from AMD/Xilinx and fpga4fun.com (KNJN LLC) and remain under their own terms; see [NOTICE.md](NOTICE.md).

## Support

- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>
- Blog and user manuals: <https://blog.opensourcesdrlab.com>

---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
