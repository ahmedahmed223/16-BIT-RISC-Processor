# tb_alu: waveform for screenshots
# set tb_alu as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_alu.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_alu}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_alu}
add_wave_divider {inputs}
add_wave -radix hex {/tb_alu/A_s}
add_wave -radix hex {/tb_alu/B_s}
add_wave -radix bin {/tb_alu/OP_s}
add_wave_divider {outputs}
add_wave -radix hex {/tb_alu/Result_s}
add_wave {/tb_alu/Zero_s}
add_wave {/tb_alu/Carry_s}
add_wave {/tb_alu/Overflow_s}
run all
