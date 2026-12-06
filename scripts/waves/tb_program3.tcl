# tb_program3: waveform for screenshots (bubble sort)
# set tb_program3 as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_program3.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_program3}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_program3}
add_wave_divider {run}
add_wave {/tb_program3/clk_s}
add_wave -radix unsigned -name {cycles} {/tb_program3/cycles_s}
add_wave -name {state} {/tb_program3/UUT/Control/state}
add_wave -name {Halted} {/tb_program3/Halted_s}
add_wave_divider {fetch}
add_wave -radix hex -name {PC} {/tb_program3/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_program3/UUT/Instr}
add_wave_divider {loop registers}
add_wave -radix unsigned -name {r1 end} {/tb_program3/UUT/Registers/Regs[1]}
add_wave -radix unsigned -name {r2 p} {/tb_program3/UUT/Registers/Regs[2]}
add_wave -radix unsigned -name {r3 A[p]} {/tb_program3/UUT/Registers/Regs[3]}
add_wave -radix unsigned -name {r4 A[p+1]} {/tb_program3/UUT/Registers/Regs[4]}
add_wave -name {MemW (swap)} {/tb_program3/UUT/MemW}
add_wave_divider {data memory words (decimal)}
add_wave -radix unsigned -name {mem[0]} {/tb_program3/UUT/DMem/RAM[1]}
add_wave -radix unsigned -name {mem[2]} {/tb_program3/UUT/DMem/RAM[3]}
add_wave -radix unsigned -name {mem[4]} {/tb_program3/UUT/DMem/RAM[5]}
add_wave -radix unsigned -name {mem[6]} {/tb_program3/UUT/DMem/RAM[7]}
add_wave -radix unsigned -name {mem[8]} {/tb_program3/UUT/DMem/RAM[9]}
add_wave -radix unsigned -name {mem[10]} {/tb_program3/UUT/DMem/RAM[11]}
run all
