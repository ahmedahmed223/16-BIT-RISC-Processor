# tb_pc_unit: waveform for screenshots
# set tb_pc_unit as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_pc_unit.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_pc_unit}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_pc_unit}
add_wave_divider {inputs}
add_wave {/tb_pc_unit/clk_s}
add_wave {/tb_pc_unit/rst_s}
add_wave -radix bin {/tb_pc_unit/PCSelect_s}
add_wave -radix hex {/tb_pc_unit/Imm_Ext_s}
add_wave -radix hex {/tb_pc_unit/Offset_s}
add_wave_divider {PC}
add_wave -radix hex {/tb_pc_unit/UUT/PC_plus2}
add_wave -radix hex {/tb_pc_unit/UUT/PC_Branch}
add_wave -radix hex {/tb_pc_unit/UUT/PC_Jump}
add_wave -radix hex {/tb_pc_unit/PC_s}
run all
