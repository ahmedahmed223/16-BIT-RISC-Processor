# tb_program2: waveform for screenshots
# set tb_program2 as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_program2.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_program2}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_program2}
add_wave_divider {clock}
add_wave {/tb_program2/clk_s}
add_wave -radix unsigned -name {cycles} {/tb_program2/cycles_s}
add_wave_divider {SM chart}
add_wave -name {state} {/tb_program2/UUT/Control/state}
add_wave -name {Halted} {/tb_program2/Halted_s}
add_wave_divider {fetch}
add_wave -radix hex -name {PC} {/tb_program2/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_program2/UUT/Instr}
add_wave_divider {write enables}
add_wave -name {RegW} {/tb_program2/UUT/RegW}
add_wave -name {MemW} {/tb_program2/UUT/MemW}
add_wave_divider {registers}
add_wave -radix hex -name {r1} {/tb_program2/UUT/Registers/Regs[1]}
add_wave -radix hex -name {r2} {/tb_program2/UUT/Registers/Regs[2]}
add_wave -radix hex -name {r3} {/tb_program2/UUT/Registers/Regs[3]}
add_wave -radix hex -name {r4} {/tb_program2/UUT/Registers/Regs[4]}
add_wave -radix hex -name {r5} {/tb_program2/UUT/Registers/Regs[5]}
add_wave -radix hex -name {r6} {/tb_program2/UUT/Registers/Regs[6]}
add_wave -radix hex -name {r7} {/tb_program2/UUT/Registers/Regs[7]}
run all
