# tb_control_fsm: waveform for screenshots
# set tb_control_fsm as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_control_fsm.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_control_fsm}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_control_fsm}
add_wave_divider {clock / reset}
add_wave {/tb_control_fsm/clk_s}
add_wave {/tb_control_fsm/rst_s}
add_wave_divider {inputs}
add_wave {/tb_control_fsm/Is_Jmp_s}
add_wave {/tb_control_fsm/Is_Halt_s}
add_wave {/tb_control_fsm/Is_Beq_s}
add_wave {/tb_control_fsm/Is_Lw_s}
add_wave {/tb_control_fsm/Is_Sw_s}
add_wave {/tb_control_fsm/Zero_s}
add_wave_divider {SM chart}
add_wave {/tb_control_fsm/UUT/state}
add_wave -radix bin {/tb_control_fsm/PCSelect_s}
add_wave {/tb_control_fsm/RegW_s}
add_wave {/tb_control_fsm/MemW_s}
add_wave {/tb_control_fsm/Instr_Load_s}
add_wave {/tb_control_fsm/Halt_s}
run all
