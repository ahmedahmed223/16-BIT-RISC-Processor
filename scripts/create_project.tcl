# builds the Vivado project for the original Zybo (xc7z010clg400-1)
# run from a Vivado 2025.2 Tcl console or:
#   vivado -mode batch -source scripts/create_project.tcl
# the project goes in RISC_CPU/vivado and points at the files in src/, sim/, constrs/
# (files are not copied, so edits there show up in the project)
# after that: Generate Bitstream, then Hardware Manager -> Program Device

set root [file normalize [file join [file dirname [info script]] ..]]

# vivado's simulator breaks if the project path has a space in it,
# so set proj_dir to a folder with no spaces before sourcing this if needed
if {![info exists proj_dir]} { set proj_dir [file join $root vivado] }

create_project RISC_CPU $proj_dir -part xc7z010clg400-1 -force
set_property target_language VHDL [current_project]
set_property simulator_language VHDL [current_project]

# design sources (CPU + zybo wrapper), the wrapper is the top for the bitstream
add_files -norecurse [glob [file join $root src *.vhd]]
add_files -norecurse [glob [file join $root src board *.vhd]]
set_property top zybo_wrapper [get_filesets sources_1]

# zybo pins
add_files -fileset constrs_1 -norecurse [list [file join $root constrs zybo_wrapper.xdc]]

# testbenches + tb_pkg
add_files -fileset sim_1 -norecurse [glob [file join $root sim *.vhd]]
set_property top tb_program1 [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]

# run every testbench until it stops on its own
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "RISC_CPU project created in $proj_dir"
