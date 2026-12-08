## ====================================================================
## Constraints for RV32I Processor Top-Level (fpga_top)
## Target Device: xc7z020clg400-1
## ====================================================================

## 1. System Clock (100 MHz oscillator)
set_property -dict { PACKAGE_PIN H16 IOSTANDARD LVCMOS33 } [get_ports { clk }]
create_clock -period 8.000 -name sys_clk_pin -waveform {0.000 4.000} [get_ports { clk }]
create_generated_clock -name cpu_clk_gen -source [get_ports { clk }] -divide_by 10 [get_pins clk_div_inst/clk_out_reg/Q]

## 2. Reset Pushbutton (Active-High)
set_property -dict { PACKAGE_PIN D19 IOSTANDARD LVCMOS33 } [get_ports { btn_reset_raw }]
set_false_path -from [get_ports { btn_reset_raw }]

## 3. USB-UART Serial Interface (TX from FPGA to PC)
set_property -dict { PACKAGE_PIN Y18 IOSTANDARD LVCMOS33 } [get_ports { uart_tx_pin }]

## 4. 16 User LEDs (Mapped to MMIO address 0x8000_0000)
set_property -dict { PACKAGE_PIN R14 IOSTANDARD LVCMOS33 } [get_ports { led[0] }]
set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } [get_ports { led[1] }]
set_property -dict { PACKAGE_PIN N16 IOSTANDARD LVCMOS33 } [get_ports { led[2] }]
set_property -dict { PACKAGE_PIN M14 IOSTANDARD LVCMOS33 } [get_ports { led[3] }]

## 5. Buttons and Switches
set_property -dict { PACKAGE_PIN D20 IOSTANDARD LVCMOS33 } [get_ports { btn[0] }]
set_property -dict { PACKAGE_PIN L20 IOSTANDARD LVCMOS33 } [get_ports { btn[1] }]
set_property -dict { PACKAGE_PIN L19 IOSTANDARD LVCMOS33 } [get_ports { btn[2] }]
set_property -dict { PACKAGE_PIN M20 IOSTANDARD LVCMOS33 } [get_ports { sw[0] }]
set_property -dict { PACKAGE_PIN M19 IOSTANDARD LVCMOS33 } [get_ports { sw[1] }]

set_false_path -from [get_ports { btn[*] sw[*] }]

## 6. Configuration Voltage & Bitstream Settings
