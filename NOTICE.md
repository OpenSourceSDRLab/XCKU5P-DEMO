# Third-party notices

This repository and its release files contain work by OpenSourceSDRLab together with third-party material. The Apache License 2.0 in [LICENSE](LICENSE) applies **only** to the files created by OpenSourceSDRLab:

- `docs/`, `hardware/`, `images/`, `README.md`
- under `vivado/`, the Verilog and constraint files of the examples that carry no third-party copyright notice:
  - `01_led_blink` and `02_flash_boot`: `led_shift.v`, `pin.xdc`
  - `06_ddr4`: `ddr4_read_write_top.v`, `ku5p_ddr4.xdc`
  - `07_hdmi`: `pin.xdc`
  - `08_sd_card`: `top.v`, `fmc_sd_chk.v`, `lw_sd_test.v`, `tb_lw_sd_test.v`, `pins.xdc`
  - `09_buzzer`: `BEEP.v`, `BEEP.xdc`
  - `10_fan_pwm`: `fan_pwm.v`, `pin.xdc`
  - `11_ds18b20`: `ds18b20_ctrl.v`, `ds18b20_drive.v`, `pin.xdc`
  - `12_uart_to_axi` and `13_ms5611`: `TOP.v`, `pin.xdc`
  - `ip_repo/ms5611_man_1.0/hdl/`

All other files keep their original copyright notices and terms, which have not been changed:

| Component | Files | Owner | Terms |
|---|---|---|---|
| TMDS (HDMI) encoder code | `07_hdmi/.../hdmi.v` (parts marked in the file; the rest by OpenSourceSDRLab) | fpga4fun.com, KNJN LLC | as stated in the file |
| UART receiver and transmitter | inside `ip_repo/uart2master_1_0/hdl/uart2master.v` (parts marked in the file) | fpga4fun.com, KNJN LLC | as stated in the file |
| RS-232 host example, extended for the UART bridge protocol (modified) | `12_uart_to_axi/host/`, `13_ms5611/host/` | fpga4fun.com, KNJN LLC; protocol and sensor code added | as stated in each file |
| AMD/Xilinx example designs (IBERT, XDMA), constraint file edited for this board | `03_qsfp_ibert_10g/imports/`, `04_qsfp_ibert_25g/imports/`, `05_pcie_xdma/imports/` | Advanced Micro Devices, Inc. / Xilinx, Inc. | as stated in each file header |
| AMD/Xilinx IP settings, block designs, generated wrappers, AXI IP templates and driver templates | `*.xci`, `*.bd`, `design_1_wrapper.v`, `ip_repo/dummy_slave_1_0/`, the AXI template parts of the other IP, and the AMD IP inside the prebuilt bitstreams in Releases | Advanced Micro Devices, Inc. / Xilinx, Inc. | AMD/Xilinx licence terms |

Software and third-party modules that are **not** included in this repository: AMD Vivado, the AMD DMA drivers for PCIe data transfers, and the third-party SD card SPI driver modules (`sd_card_top.v`, `sd_card_cmd.v`, `sd_card_sec_read_write.v`, `spi_master.v`) used by `08_sd_card` (supply your own implementation when rebuilding from source; the prebuilt bitstream in Releases can be used directly).

"AMD", "Xilinx", "Kintex", "UltraScale+" and "Vivado", and other product names, are trademarks of their respective owners. They are used here only to describe compatibility and do not imply endorsement.
