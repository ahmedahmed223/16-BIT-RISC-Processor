# tb_sra: waveform for screenshots (sra extension)
# set tb_sra as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_sra.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_sra}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_sra}
add_wave_divider {clock}
add_wave {/tb_sra/clk_s}
add_wave -radix unsigned -name {cycles} {/tb_sra/cycles_s}
add_wave_divider {SM chart}
add_wave -name {state} {/tb_sra/UUT/Control/state}
add_wave -name {Halted} {/tb_sra/Halted_s}
add_wave_divider {fetch}
add_wave -radix hex -name {PC} {/tb_sra/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_sra/UUT/Instr}
add_wave_divider {ALU}
add_wave -radix bin -name {OP} {/tb_sra/UUT/OP}
add_wave -radix hex -name {ALU A (SR1 data)} {/tb_sra/UUT/SR1_Data}
add_wave -radix hex -name {ALU B} {/tb_sra/UUT/ALU_B}
add_wave -radix hex -name {ALU_Result} {/tb_sra/UUT/ALU_Result}
add_wave -name {Zero} {/tb_sra/UUT/Zero}
add_wave_divider {write enables}
add_wave -name {RegW} {/tb_sra/UUT/RegW}
add_wave -name {MemW} {/tb_sra/UUT/MemW}
add_wave_divider {registers}
add_wave -radix hex -name {r1} {/tb_sra/UUT/Registers/Regs[1]}
add_wave -radix hex -name {r2} {/tb_sra/UUT/Registers/Regs[2]}
add_wave -radix hex -name {r3} {/tb_sra/UUT/Registers/Regs[3]}
add_wave -radix hex -name {r4} {/tb_sra/UUT/Registers/Regs[4]}
add_wave -radix hex -name {r5} {/tb_sra/UUT/Registers/Regs[5]}
add_wave -radix hex -name {r6} {/tb_sra/UUT/Registers/Regs[6]}
add_wave -radix hex -name {r7} {/tb_sra/UUT/Registers/Regs[7]}
run all
