## Zybo (xc7z010clg400-1), pins from our Lab 3 / Lab 4 constraints

## 125 MHz clock
set_property -dict { PACKAGE_PIN L16 IOSTANDARD LVCMOS33 } [get_ports Clk]
create_clock -add -name sys_clk_pin -period 8.00 -waveform {0 4} [get_ports Clk]

## buttons: BTN0 reset, BTN1 step, BTN2 viewer page, BTN3 program select
set_property -dict { PACKAGE_PIN R18 IOSTANDARD LVCMOS33 } [get_ports {Btn[0]}]
set_property -dict { PACKAGE_PIN P16 IOSTANDARD LVCMOS33 } [get_ports {Btn[1]}]
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports {Btn[2]}]
set_property -dict { PACKAGE_PIN Y16 IOSTANDARD LVCMOS33 } [get_ports {Btn[3]}]

## switches: SW2-0 viewer word, SW3 run mode
set_property -dict { PACKAGE_PIN G15 IOSTANDARD LVCMOS33 } [get_ports {Sw[0]}]
set_property -dict { PACKAGE_PIN P15 IOSTANDARD LVCMOS33 } [get_ports {Sw[1]}]
set_property -dict { PACKAGE_PIN W13 IOSTANDARD LVCMOS33 } [get_ports {Sw[2]}]
set_property -dict { PACKAGE_PIN T16 IOSTANDARD LVCMOS33 } [get_ports {Sw[3]}]

## LEDs: LED0 HALT, LED1 page, LED2 Program 2, LED3 CPU clock
set_property -dict { PACKAGE_PIN M14 IOSTANDARD LVCMOS33 } [get_ports {Led[0]}]
set_property -dict { PACKAGE_PIN M15 IOSTANDARD LVCMOS33 } [get_ports {Led[1]}]
set_property -dict { PACKAGE_PIN G14 IOSTANDARD LVCMOS33 } [get_ports {Led[2]}]
set_property -dict { PACKAGE_PIN D18 IOSTANDARD LVCMOS33 } [get_ports {Led[3]}]

## 7 seg Pmod, top rows of JC and JD 
set_property -dict { PACKAGE_PIN V15 IOSTANDARD LVCMOS33 } [get_ports {SS_out[0]}]
set_property -dict { PACKAGE_PIN W15 IOSTANDARD LVCMOS33 } [get_ports {SS_out[1]}]
set_property -dict { PACKAGE_PIN T11 IOSTANDARD LVCMOS33 } [get_ports {SS_out[2]}]
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } [get_ports {SS_out[3]}]
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 } [get_ports {SS_out[4]}]
set_property -dict { PACKAGE_PIN T15 IOSTANDARD LVCMOS33 } [get_ports {SS_out[5]}]
set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } [get_ports {SS_out[6]}]
set_property -dict { PACKAGE_PIN R14 IOSTANDARD LVCMOS33 } [get_ports anode]

set_property CFGBVS VCCO        [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
