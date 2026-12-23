# Run Vivado in an empty build directory: vivado -mode batch -source build.tcl
set here [file dirname [file normalize [info script]]]
set output_dir [file join $here build]
file mkdir $output_dir
create_project ddr3_test [file join $output_dir ddr3_test] -part xc7a35tftg256-2 -force
add_files [file join $here ddr_sweep.v]
create_bd_design bench
proc ip {name type} {
    create_bd_cell -type ip -vlnv xilinx.com:ip:$type:* $name
}
proc wire {a args} {
    foreach b $args {connect_bd_net [get_bd_pins $a] [get_bd_pins $b]}
}
set mig [ip ram mig_7series]
# Reuse the generated MIG XML writer from the board project without creating
# its processor, Ethernet controllers or other peripherals.
set fd [open [file join $here ../System_Design/bd/System.tcl]]
set script [read $fd]
close $fd
set procname write_mig_file_System_mig_7series_0_0
set first [string first "proc $procname " $script]
set last [string first "# End of $procname" $script $first]
if {$first < 0 || $last < 0} {error "Board MIG configuration missing"}
eval [string range $script $first [expr {$last - 1}]]
set ram_ip [get_ips [get_property CONFIG.Component_Name $mig]]
set xml [file join [get_property IP_DIR $ram_ip] mig_b.prj]
$procname $xml
set fd [open $xml r]
set board_xml [read $fd]
close $fd
set width_tag {<C0_S_AXI_DATA_WIDTH>32</C0_S_AXI_DATA_WIDTH>}
if {[string first $width_tag $board_xml] < 0} {error "Unexpected board MIG AXI width"}
set fd [open $xml w]
puts -nonewline $fd [string map [list $width_tag {<C0_S_AXI_DATA_WIDTH>128</C0_S_AXI_DATA_WIDTH>}] $board_xml]
close $fd
set_property -dict {CONFIG.BOARD_MIG_PARAM Custom CONFIG.MIG_DONT_TOUCH_PARAM Custom CONFIG.RESET_BOARD_INTERFACE Custom CONFIG.XML_INPUT_FILE mig_b.prj} $mig
set pll [ip refclk_gen clk_wiz]
set_property -dict {CONFIG.PRIM_IN_FREQ 100 CONFIG.CLKOUT1_REQUESTED_OUT_FREQ 200 CONFIG.USE_RESET false CONFIG.USE_LOCKED true} $pll
set clk [create_bd_port -dir I -type clk sys_clk]
set_property CONFIG.FREQ_HZ 100000000 $clk
connect_bd_net $clk [get_bd_pins refclk_gen/clk_in1]
wire refclk_gen/clk_out1 ram/sys_clk_i
wire refclk_gen/locked ram/sys_rst
set rst [ip reset proc_sys_reset]
wire ram/ui_clk_sync_rst reset/ext_reset_in
wire ram/mmcm_locked reset/dcm_locked
set tester [create_bd_cell -type module -reference ddr_sweep tester]
set status [ip status_vio vio]
set_property -dict {CONFIG.C_NUM_PROBE_OUT 0 CONFIG.C_NUM_PROBE_IN 8 CONFIG.C_PROBE_IN0_WIDTH 1 CONFIG.C_PROBE_IN1_WIDTH 32 CONFIG.C_PROBE_IN2_WIDTH 4 CONFIG.C_PROBE_IN3_WIDTH 28 CONFIG.C_PROBE_IN4_WIDTH 128 CONFIG.C_PROBE_IN5_WIDTH 128 CONFIG.C_PROBE_IN6_WIDTH 1 CONFIG.C_PROBE_IN7_WIDTH 28} $status
wire ram/ui_clk reset/slowest_sync_clk tester/clk status_vio/clk
wire reset/peripheral_aresetn ram/aresetn tester/resetn
wire ram/init_calib_complete tester/calibrated status_vio/probe_in0
foreach {i sig} {1 passes 2 failure 3 failure_address 4 expected_at_failure 5 actual_at_failure 6 reading 7 progress} {
    wire tester/$sig status_vio/probe_in$i
}
connect_bd_intf_net [get_bd_intf_pins -of_objects $tester -filter {MODE == Master}] [get_bd_intf_pins ram/S_AXI]
connect_bd_net [get_bd_pins tester/pass_led] [create_bd_port -dir O pass_led]
set ddr [create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddrx_rtl:1.0 ddr3]
connect_bd_intf_net $ddr [get_bd_intf_pins ram/DDR3]
set led [create_bd_port -dir O init_calib_complete]
connect_bd_net [get_bd_pins ram/init_calib_complete] $led
assign_bd_address
validate_bd_design
save_bd_design
set bd [get_files bench.bd]
set_property synth_checkpoint_mode None $bd
generate_target all $bd
add_files [make_wrapper -files $bd -top]
add_files -fileset constrs_1 [file join $here board.xdc]
set_property top bench_wrapper [current_fileset]
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {error "Implementation failed"}
open_run impl_1
foreach kind {min max} {
    set paths [get_timing_paths -delay_type $kind -max_paths 1]
    if {![llength $paths] || [get_property SLACK $paths] < 0} {error "Failed $kind timing check"}
}
puts "BENCH_READY [get_property DIRECTORY [get_runs impl_1]]/bench_wrapper.bit"
