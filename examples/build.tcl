# Non-project Vivado build for the bring-up design in examples/
#
#   vivado -mode batch -source build.tcl
#
# Output: build/bringup.bit plus timing and utilisation reports.

set script_dir [file dirname [file normalize [info script]]]
set out_dir    [file join $script_dir build]
file mkdir $out_dir

set_part xcku025-ffva1156-1-c

read_verilog -sv [glob [file join $script_dir rtl *.sv]]
read_xdc [file join $script_dir bringup.xdc]

synth_design -top bringup_top
opt_design
place_design
route_design

report_timing_summary -file [file join $out_dir timing_summary.rpt]
report_utilization    -file [file join $out_dir utilization.rpt]

# Stop if timing is not met
set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -setup]]
if {$wns ne "" && $wns < 0} {
    error "Timing not met: WNS = $wns ns"
}

write_bitstream -force [file join $out_dir bringup.bit]
