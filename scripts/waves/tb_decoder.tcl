# tb_decoder: waveform for screenshots
# set tb_decoder as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_decoder.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_decoder}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_decoder}
add_wave_divider {instruction}
add_wave -radix hex {/tb_decoder/Instr_s}
add_wave_divider {fields}
add_wave -radix unsigned {/tb_decoder/rs_s}
add_wave -radix unsigned {/tb_decoder/rt_s}
add_wave -radix unsigned {/tb_decoder/rd_s}
add_wave -radix hex {/tb_decoder/Imm_Ext_s}
add_wave -radix hex {/tb_decoder/Offset_s}
add_wave_divider {decoded signals}
add_wave {/tb_decoder/DRSelect_s}
add_wave {/tb_decoder/REGorIMM_s}
add_wave {/tb_decoder/ALUorMEM_s}
add_wave -radix bin {/tb_decoder/OP_s}
add_wave_divider {instruction type}
add_wave {/tb_decoder/Is_Jmp_s}
add_wave {/tb_decoder/Is_Halt_s}
add_wave {/tb_decoder/Is_Beq_s}
add_wave {/tb_decoder/Is_Lw_s}
add_wave {/tb_decoder/Is_Sw_s}
run all
