# tb_bne: waveform for screenshots (bne extension)
# set tb_bne as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_bne.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_bne}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_bne}
add_wave_divider {clock}
add_wave {/tb_bne/clk_s}
add_wave -radix unsigned -name {cycles} {/tb_bne/cycles_s}
add_wave_divider {SM chart}
add_wave -name {state} {/tb_bne/UUT/Control/state}
add_wave -name {Halted} {/tb_bne/Halted_s}
add_wave_divider {fetch}
add_wave -radix hex -name {PC} {/tb_bne/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_bne/UUT/Instr}
add_wave_divider {ALU}
add_wave -radix bin -name {OP} {/tb_bne/UUT/OP}
add_wave -radix hex -name {ALU A (SR1 data)} {/tb_bne/UUT/SR1_Data}
add_wave -radix hex -name {ALU B} {/tb_bne/UUT/ALU_B}
add_wave -radix hex -name {ALU_Result} {/tb_bne/UUT/ALU_Result}
add_wave -name {Zero} {/tb_bne/UUT/Zero}
add_wave -radix bin -name {PCSelect} {/tb_bne/UUT/PCSelect}
add_wave_divider {write enables}
add_wave -name {RegW} {/tb_bne/UUT/RegW}
add_wave -name {MemW} {/tb_bne/UUT/MemW}
add_wave_divider {registers}
add_wave -radix hex -name {r1} {/tb_bne/UUT/Registers/Regs[1]}
add_wave -radix hex -name {r2} {/tb_bne/UUT/Registers/Regs[2]}
add_wave -radix hex -name {r3} {/tb_bne/UUT/Registers/Regs[3]}
add_wave -radix hex -name {r4} {/tb_bne/UUT/Registers/Regs[4]}
run all
