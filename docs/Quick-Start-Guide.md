---
title: XCKU5P-DEMO Quick Start Guide
product: XCKU5P-DEMO
doc_id: OSSDRLAB-XCKU5P-DEMO-QSG
version: 1.0
date: 2026-11-28
repo: https://github.com/OpenSourceSDRLab/XCKU5P-DEMO
---

<!-- ossl:header -->
<p><a href="https://www.opensourcesdrlab.com"><img src="../images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# XCKU5P-DEMO Quick Start Guide

| Product | Document | Version | Date |
|---|---|---|---|
| XCKU5P-DEMO | OSSDRLAB-XCKU5P-DEMO-QSG | 1.0 | 2026-11-28 |
<!-- /ossl:header -->

## 1. Overview

The XCKU5P-DEMO is a development board built around the AMD Kintex UltraScale+ XCKU5P FPGA (FFVB676). It provides 1 GB of DDR4, PCIe x4, a QSFP cage, an FMC HPC connector, HDMI output, Gigabit Ethernet, a microSD slot and several small peripherals.

This guide shows how to program the board and how to run the 13 example designs in this repository.

## 2. What you need

| Item | Notes |
|---|---|
| XCKU5P-DEMO board | |
| 12 V power supply | for bench use, through the board's power jack |
| USB Type-C cable | JTAG and two UARTs |
| PC with Vivado 2024.1 | download from AMD: <https://www.xilinx.com/support/download.html> |
| Prebuilt files | `XCKU5P-DEMO_prebuilt_Vivado2024.1.zip` from the [Releases](../../../releases) page |
| QSFP module or loopback | examples 03 and 04 |
| HDMI monitor and cable | example 07 |
| microSD card | example 08. The test writes to the card: use an empty one |
| 4-wire 12 V fan | example 10 |
| DS18B20 temperature sensor | example 11 |
| Linux PC with a free PCIe slot (x4 or larger) | example 05 |

## 3. Board connectors and controls

| Reference | Function |
|---|---|
| J7, SW1 | 12 V power input and power switch |
| J6 | USB Type-C: JTAG and two UARTs |
| J5 | FMC HPC connector |
| J14 | QSFP cage |
| J13 | HDMI output |
| J4 | Gigabit Ethernet (RJ45) |
| J1, J2, J3, J12 | 2x6 expansion headers (J12 is level-shifted) |
| J8 | microSD slot |
| J10 | 4-wire fan header |
| J11 | DS18B20 sensor header |
| Edge connector | PCIe x4 |
| K1 – K4 | user push buttons (KEY_PL0 – KEY_PL3) |
| SW2 | reset button: reloads the FPGA configuration from flash |
| SW3 | 4-way DIP switch |
| LD0 – LD7 | user LEDs (high = on) |
| LD10 | FPGA configuration done |

See `hardware/XCKU5P-DEMO_Schematic.pdf` for the full schematic. Check the FMC I/O voltage (VADJ, power sheet) before you plug in an FMC module.

## 4. Program the board

### 4.1 Over JTAG

1. Connect the USB Type-C cable, then power the board and switch it on.
2. In Vivado open **Hardware Manager** > **Open Target** > **Auto Connect**.
3. Right-click the XCKU5P device, choose **Program Device**, select the `.bit` file (and the `.ltx` file if the example has one).

A JTAG configuration is lost when the board is powered off.

### 4.2 Into the Quad-SPI flash

1. For your own designs, add these lines to the constraints file and enable **-bin_file** in the bitstream settings:

        set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
        set_property CONFIG_MODE SPIx4 [current_design]
        set_property BITSTREAM.CONFIG.CONFIGRATE 51.0 [current_design]
        set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
        set_property BITSTREAM.CONFIG.UNUSEDPIN Pullup [current_design]

2. In Hardware Manager right-click the device and choose **Add Configuration Memory Device**. Select `mt25qu128-spi-x1_x2_x4` (not the x8 variant, which is for two flash chips).
3. Select the `.bin` file and program the flash.
4. Power-cycle the board or press **SW2**. LD10 lights when the FPGA has loaded from flash.

> **Tip:** use folder paths made of English letters only for Vivado projects.

## 5. Example designs

| Folder | What it does | What you should see |
|---|---|---|
| `01_led_blink` | LED chaser | LD0 – LD7 light one after another, about once per second |
| `02_flash_boot` | LED chaser with the flash settings of section 4.2 | the design starts again after a power cycle |
| `03_qsfp_ibert_10g` | IBERT test of the four QSFP lanes at 10 Gb/s | links and eye scans in Vivado |
| `04_qsfp_ibert_25g` | The same test at 25 Gb/s | links and eye scans in Vivado |
| `05_pcie_xdma` | AMD XDMA example, PCIe Gen3 x4, four DMA channels | the Linux PC lists the card |
| `06_ddr4` | DDR4 controller test design | LD7 lights when memory calibration has completed |
| `07_hdmi` | HDMI test pattern | test pattern on the monitor, LD5 blinks |
| `08_sd_card` | microSD sector write and read test (see section 5.5) | only LD2 stays lit when the test has passed |
| `09_buzzer` | Plays a musical scale | the buzzer repeats the scale; hold K1 to silence it |
| `10_fan_pwm` | PWM fan control with speed read-back | the fan runs; the LEDs show the speed count |
| `11_ds18b20` | Reads the DS18B20 sensor | the LEDs show the temperature in °C as two BCD digits |
| `12_uart_to_axi` | UART to AXI4-Lite bridge | the host program reports that the register test passed |
| `13_ms5611` | MS5611 pressure sensor over the UART bridge | pressure, temperature and height in the host program |

### 5.1 QSFP eye test (03, 04)

1. Fit a QSFP module with a loopback, or a loopback plug, in J14.
2. Program the bitstream together with its `.ltx` file.
3. Open **Serial I/O Links** > **Auto-detect Links**. Reset the error counters.
4. Right-click a link and choose **Create Scan** to see the eye diagram.

### 5.2 PCIe (05)

1. Program the `.bin` file into the flash (section 4.2).
2. **Switch the PC off**, insert the board into a PCIe slot, then switch the PC on. Never insert or remove the card while the PC is powered.
3. In a terminal run:

        lspci | grep Xilinx

    The card appears as `Xilinx Corporation Device 9034`.

### 5.3 DDR4 (06)

The design runs the DDR4 controller on the board memory. Program it with its `.ltx` file; LD7 lights when calibration has completed. Pressing K4 resets the controller.

### 5.4 HDMI (07)

Connect the monitor to J13 and program the design.

> **Note when rebuilding:** the video mode selected by the `define` at the top of `hdmi.v` and the two outputs of the clocking wizard (pixel clock and 10 × pixel clock) must match. In the project as supplied they do not: `hdmi.v` selects 1920×1080 while the clocking wizard produces 25 MHz and 250 MHz (the 640×480 mode). Select matching values before you generate a new bitstream.

### 5.5 microSD card (08)

Insert an empty microSD card into J8 and program the prebuilt bitstream from Releases; LD2 stays lit when the sector write/read check passes. The SD card SPI driver modules (`sd_card_top.v`, `sd_card_cmd.v`, `sd_card_sec_read_write.v`, `spi_master.v`) are third-party code and are not included in this repository — supply your own implementation when rebuilding from source, or use the prebuilt `.bit` in Releases directly.

### 5.6 UART bridge and pressure sensor (12, 13)

1. Program the bitstream.
2. Find the board's serial ports in the Windows Device Manager.
3. In `host/uart2axi_test.c` (project 12) or `host/uart2axi_ms5611.c` (project 13), set the COM port number in `main()`, compile with a Windows C compiler and run. The link runs at 115200 baud. Try the other serial port if there is no answer.

The bridge protocol (all multi-byte fields most significant byte first):

| Direction | Bytes |
|---|---|
| Write request | `55 AA 05`, address (4), data (4), checksum (1) |
| Write reply | 1 status byte |
| Read request | `55 AA 03`, address (4), checksum (1) |
| Read reply | data (4), error (1), checksum (1) |

A request checksum is the low byte of the sum of the address and data bytes. The test register block is at address `0x44A00000`.

## 6. Rebuild from source

1. Open the `.xpr` file in the project folder with Vivado 2024.1.
2. If Vivado reports that IP output products are missing, right-click the IP (or the block design) and choose **Generate Output Products**.
3. **Generate Bitstream**.

The repository holds sources and IP settings only; Vivado recreates all generated files. For `08_sd_card`, the third-party SD card SPI driver modules (`sd_card_top.v`, `sd_card_cmd.v`, `sd_card_sec_read_write.v`, `spi_master.v`) are not included in this repository and must be supplied before rebuilding; the prebuilt `.bit` in Releases can be used directly.

## 7. Support

- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>

<!-- ossl:footer -->
---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
<!-- /ossl:footer -->
