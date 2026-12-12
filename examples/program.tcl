# Load build/bringup.bit into the FPGA (SRAM, lost at power-off)
#
#   vivado -mode batch -source program.tcl

set script_dir [file dirname [file normalize [info script]]]

open_hw_manager
connect_hw_server
open_hw_target

set dev [lindex [get_hw_devices xcku025*] 0]
current_hw_device $dev
set_property PROGRAM.FILE [file join $script_dir build bringup.bit] $dev
program_hw_devices $dev

close_hw_target
disconnect_hw_server
close_hw_manager
