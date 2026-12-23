# -----------------------------------------------------------------------------
# build.tcl - QSFP control-pin tester (v2) for the KU025 board.
#   vivado -mode batch -source scripts/build.tcl
# Outputs in out/: qsfp_ctl.bit, qsfp_ctl.ltx, timing.rpt
# -----------------------------------------------------------------------------
set root [file normalize [file join [file dirname [info script]] ..]]
set part xcku025-ffva1156-1-c
file mkdir $root/out

create_project -force qsfp_ctl $root/build -part $part
add_files [glob $root/rtl/*.sv]
add_files -fileset constrs_1 $root/constr/qsfp_ctl.xdc
set_property top qsfp_ctl_top [current_fileset]

# VIO: 3 inputs, 5 outputs (widths as listed in qsfp_ctl_top.sv).
# Device address starts at 0x50; every pin output starts released.
create_ip -name vio -vendor xilinx.com -library ip -module_name vio_0
set_property -dict [list \
    CONFIG.C_NUM_PROBE_IN {3} CONFIG.C_NUM_PROBE_OUT {5} CONFIG.C_EN_PROBE_IN_ACTIVITY {0} \
    CONFIG.C_PROBE_IN0_WIDTH {8} CONFIG.C_PROBE_IN1_WIDTH {16} CONFIG.C_PROBE_IN2_WIDTH {8} \
    CONFIG.C_PROBE_OUT0_WIDTH {1} CONFIG.C_PROBE_OUT1_WIDTH {7} CONFIG.C_PROBE_OUT2_WIDTH {8} \
    CONFIG.C_PROBE_OUT3_WIDTH {4} CONFIG.C_PROBE_OUT4_WIDTH {1} \
    CONFIG.C_PROBE_OUT1_INIT_VAL {0x50} \
] [get_ips vio_0]
generate_target all [get_ips vio_0]

launch_runs impl_1 -to_step write_bitstream -jobs 8
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "QSFP-CTL: implementation failed" }

open_run impl_1
report_timing_summary -file $root/out/timing.rpt
report_io -file $root/out/io.rpt
write_debug_probes -force $root/out/qsfp_ctl.ltx
file copy -force [get_property DIRECTORY [get_runs impl_1]]/qsfp_ctl_top.bit $root/out/qsfp_ctl.bit
puts "QSFP-CTL: done -> $root/out"
