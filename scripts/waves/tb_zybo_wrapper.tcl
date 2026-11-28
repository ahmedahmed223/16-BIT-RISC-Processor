# tb_zybo_wrapper: waveform for screenshots
# set tb_zybo_wrapper as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_zybo_wrapper.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_zybo_wrapper}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_zybo_wrapper}
add_wave_divider {board inputs}
add_wave {/tb_zybo_wrapper/Clk_s}
add_wave -radix bin {/tb_zybo_wrapper/Btn_s}
add_wave -radix bin {/tb_zybo_wrapper/Sw_s}
add_wave_divider {board outputs}
add_wave -radix bin {/tb_zybo_wrapper/Led_s}
add_wave -radix bin {/tb_zybo_wrapper/SS_out_s}
add_wave {/tb_zybo_wrapper/anode_s}
add_wave_divider {inside the wrapper}
add_wave {/tb_zybo_wrapper/UUT/cpu_clk}
add_wave {/tb_zybo_wrapper/UUT/prog_sel}
add_wave {/tb_zybo_wrapper/UUT/page}
add_wave -radix unsigned {/tb_zybo_wrapper/UUT/View_Address}
add_wave -radix hex {/tb_zybo_wrapper/UUT/View_Data}
add_wave_divider {CPU}
add_wave {/tb_zybo_wrapper/UUT/CPU/Control/state}
add_wave -radix hex {/tb_zybo_wrapper/UUT/CPU/PC}
add_wave -radix hex {/tb_zybo_wrapper/UUT/CPU/Instr}
run all
