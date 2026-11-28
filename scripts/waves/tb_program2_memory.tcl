# tb_program2_memory: waveform for screenshots
# set tb_program2 as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_program2_memory.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_program2_memory}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_program2_memory}
add_wave_divider {run}
add_wave -radix unsigned -name {cycles} {/tb_program2/cycles_s}
add_wave -name {Halted} {/tb_program2/Halted_s}
add_wave_divider {data memory words (decimal)}
add_wave -radix unsigned -name {mem[0]} {/tb_program2/UUT/DMem/RAM[1]}
add_wave -radix unsigned -name {mem[2]} {/tb_program2/UUT/DMem/RAM[3]}
add_wave -radix unsigned -name {mem[4]} {/tb_program2/UUT/DMem/RAM[5]}
add_wave -radix unsigned -name {mem[6]} {/tb_program2/UUT/DMem/RAM[7]}
add_wave -radix unsigned -name {mem[8]} {/tb_program2/UUT/DMem/RAM[9]}
add_wave -radix unsigned -name {mem[10]} {/tb_program2/UUT/DMem/RAM[11]}
add_wave -radix unsigned -name {mem[12]} {/tb_program2/UUT/DMem/RAM[13]}
add_wave -radix unsigned -name {mem[14]} {/tb_program2/UUT/DMem/RAM[15]}
add_wave -radix unsigned -name {mem[16]} {/tb_program2/UUT/DMem/RAM[17]}
add_wave -radix unsigned -name {mem[18]} {/tb_program2/UUT/DMem/RAM[19]}
run all
