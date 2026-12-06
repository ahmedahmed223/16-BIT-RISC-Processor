# tb_xor: waveform for screenshots (xor extension)
# set tb_xor as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_xor.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_xor}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_xor}
add_wave_divider {clock}
add_wave {/tb_xor/clk_s}
add_wave -radix unsigned -name {cycles} {/tb_xor/cycles_s}
add_wave_divider {SM chart}
add_wave -name {state} {/tb_xor/UUT/Control/state}
add_wave -name {Halted} {/tb_xor/Halted_s}
add_wave_divider {fetch}
add_wave -radix hex -name {PC} {/tb_xor/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_xor/UUT/Instr}
add_wave_divider {ALU}
add_wave -radix bin -name {OP} {/tb_xor/UUT/OP}
add_wave -radix hex -name {ALU A (SR1 data)} {/tb_xor/UUT/SR1_Data}
add_wave -radix hex -name {ALU B} {/tb_xor/UUT/ALU_B}
add_wave -radix hex -name {ALU_Result} {/tb_xor/UUT/ALU_Result}
add_wave -name {Zero} {/tb_xor/UUT/Zero}
add_wave_divider {write enables}
add_wave -name {RegW} {/tb_xor/UUT/RegW}
add_wave -name {MemW} {/tb_xor/UUT/MemW}
add_wave_divider {registers}
add_wave -radix hex -name {r1} {/tb_xor/UUT/Registers/Regs[1]}
add_wave -radix hex -name {r2} {/tb_xor/UUT/Registers/Regs[2]}
add_wave -radix hex -name {r3} {/tb_xor/UUT/Registers/Regs[3]}
add_wave -radix hex -name {r4} {/tb_xor/UUT/Registers/Regs[4]}
add_wave -radix hex -name {r5} {/tb_xor/UUT/Registers/Regs[5]}
add_wave -radix hex -name {r6} {/tb_xor/UUT/Registers/Regs[6]}
run all
