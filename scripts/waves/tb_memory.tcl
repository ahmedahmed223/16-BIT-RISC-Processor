# tb_memory: waveform for screenshots
# set tb_memory as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_memory.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_memory}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_memory}
add_wave_divider {program memory}
add_wave -radix hex {/tb_memory/PAddr_s}
add_wave -radix hex {/tb_memory/Instr1_s}
add_wave -radix hex {/tb_memory/Instr2_s}
add_wave_divider {data memory}
add_wave {/tb_memory/clk_s}
add_wave {/tb_memory/MemW_s}
add_wave -radix hex {/tb_memory/DAddr_s}
add_wave -radix hex {/tb_memory/Write_Data_s}
add_wave -radix hex {/tb_memory/Read_Data_s}
add_wave -radix hex {/tb_memory/View_Address_s}
add_wave -radix hex {/tb_memory/View_Data_s}
run all
