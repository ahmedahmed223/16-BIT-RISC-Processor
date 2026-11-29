# tb_regfile: waveform for screenshots
# set tb_regfile as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_regfile.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_regfile}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_regfile}
add_wave_divider {clock / reset}
add_wave {/tb_regfile/clk_s}
add_wave {/tb_regfile/rst_s}
add_wave_divider {write port}
add_wave {/tb_regfile/RegW_s}
add_wave -radix unsigned {/tb_regfile/DR_s}
add_wave -radix hex {/tb_regfile/Write_Data_s}
add_wave_divider {read ports}
add_wave -radix unsigned {/tb_regfile/SR1_s}
add_wave -radix hex {/tb_regfile/SR1_Data_s}
add_wave -radix unsigned {/tb_regfile/SR2_s}
add_wave -radix hex {/tb_regfile/SR2_Data_s}
add_wave_divider {registers r0-r7}
add_wave -radix hex {/tb_regfile/UUT/Regs}
run all
