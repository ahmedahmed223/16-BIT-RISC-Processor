# tb_program1_datapath: waveform for screenshots
# set tb_program1 as top, Run Behavioral Simulation, then in the Tcl console:
#   source scripts/waves/tb_program1_datapath.tcl
# opens a new wave window with only these signals
restart
# close this window if it is already open (running the script again)
set old_wave [get_wave_configs -quiet {tb_program1_datapath}]
if {$old_wave ne ""} { close_wave_config -force $old_wave }
create_wave_config {tb_program1_datapath}
add_wave_divider {SM chart}
add_wave -name {state} {/tb_program1/UUT/Control/state}
add_wave -radix bin -name {PCSelect} {/tb_program1/UUT/PCSelect}
add_wave -radix hex -name {PC} {/tb_program1/UUT/PC}
add_wave -radix hex -name {Instr} {/tb_program1/UUT/Instr}
add_wave_divider {decode}
add_wave -radix unsigned -name {rs} {/tb_program1/UUT/rs}
add_wave -radix unsigned -name {rt} {/tb_program1/UUT/rt}
add_wave -radix hex -name {Imm_Ext} {/tb_program1/UUT/Imm_Ext}
add_wave -radix bin -name {OP} {/tb_program1/UUT/OP}
add_wave_divider {muxes}
add_wave -name {DRSelect (MUX 1)} {/tb_program1/UUT/DRSelect}
add_wave -name {REGorIMM (MUX 2)} {/tb_program1/UUT/REGorIMM}
add_wave -name {ALUorMEM (MUX 3)} {/tb_program1/UUT/ALUorMEM}
add_wave_divider {execute / memory / write back}
add_wave -radix hex -name {ALU_Result} {/tb_program1/UUT/ALU_Result}
add_wave -radix hex -name {Mem_Data} {/tb_program1/UUT/Mem_Data}
add_wave -radix hex -name {Reg_In} {/tb_program1/UUT/Reg_In}
add_wave -name {RegW} {/tb_program1/UUT/RegW}
add_wave -radix hex -name {r4} {/tb_program1/UUT/Registers/Regs[4]}
run all
