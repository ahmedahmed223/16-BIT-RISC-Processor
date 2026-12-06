# tb_ori: waveform for screenshots (ori extension)
# set tb_ori as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_ori.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_ori}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_ori}
add_wave_divider {clock}
add_wave {/tb_ori/clk_s}
add_wave -radix unsigned -name {cycles} {/tb_ori/cycles_s}
add_wave_divider {SM chart}
add_wave -name {state} {/tb_ori/UUT/Control/state}
add_wave -name {Halted} {/tb_ori/Halted_s}
add_wave_divider {fetch}
add_wave -radix hex -name {PC} {/tb_ori/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_ori/UUT/Instr}
add_wave_divider {ALU}
add_wave -radix bin -name {OP} {/tb_ori/UUT/OP}
add_wave -radix hex -name {ALU A (SR1 data)} {/tb_ori/UUT/SR1_Data}
add_wave -radix hex -name {ALU B} {/tb_ori/UUT/ALU_B}
add_wave -radix hex -name {ALU_Result} {/tb_ori/UUT/ALU_Result}
add_wave -name {Zero} {/tb_ori/UUT/Zero}
add_wave -radix hex -name {Imm_Ext} {/tb_ori/UUT/Imm_Ext}
add_wave -name {REGorIMM (MUX 2)} {/tb_ori/UUT/REGorIMM}
add_wave_divider {write enables}
add_wave -name {RegW} {/tb_ori/UUT/RegW}
add_wave -name {MemW} {/tb_ori/UUT/MemW}
add_wave_divider {registers}
add_wave -radix hex -name {r1} {/tb_ori/UUT/Registers/Regs[1]}
add_wave -radix hex -name {r2} {/tb_ori/UUT/Registers/Regs[2]}
add_wave -radix hex -name {r3} {/tb_ori/UUT/Registers/Regs[3]}
add_wave -radix hex -name {r4} {/tb_ori/UUT/Registers/Regs[4]}
add_wave -radix hex -name {r5} {/tb_ori/UUT/Registers/Regs[5]}
run all
