# With no arguments use the local implementation, or the packaged pair on a fresh extraction.
if {![llength $argv]} {
    set here [file dirname [file normalize [info script]]]
    set impl [file join $here build ddr3_test ddr3_test.runs impl_1]
    if {![file isdirectory $impl]} {set impl [file join $here prebuilt]}
    set argv [list [file join $impl bench_wrapper.bit] [file join $impl bench_wrapper.ltx]]
}
# vivado -mode batch -source test.tcl -tclargs <bitstream> <probes.ltx> [seconds]
if {[llength $argv] ni {2 3}} {error "Supply the bench .bit and .ltx files, optionally a duration in seconds"}
lassign $argv bit ltx duration
if {$duration eq ""} {set duration 120}
if {![string is integer -strict $duration] || $duration < 1} {error "Invalid duration"}
foreach file [list $bit $ltx] {if {![file isfile $file]} {error "Missing $file"}}
puts "DDR3L test: $bit with $ltx for $duration seconds"
open_hw_manager
connect_hw_server
set targets [get_hw_targets]
if {[llength $targets] != 1} {error "Expected one cable, found $targets"}
set target [lindex $targets 0]
set_property PARAM.FREQUENCY 3000000 $target
open_hw_target $target
set dev [get_hw_devices -filter {PART == xc7a35t}]
if {[llength $dev] != 1} {error "Expected one XC7A35T, found $dev"}
current_hw_device $dev
set_property PROGRAM.FILE [file normalize $bit] $dev
set_property PROBES.FILE [file normalize $ltx] $dev
program_hw_devices $dev
refresh_hw_device $dev
set vio [get_hw_vios -of_objects $dev]
if {[llength $vio] != 1} {error "Expected one DDR status VIO"}
foreach probe [get_hw_probes -of_objects $vio] {
    set index [get_property PROBE_PORT $probe]
    set p($index) $probe
    set_property INPUT_VALUE_RADIX HEX $probe
}
for {set i 0} {$i < 8} {incr i} {if {![info exists p($i)]} {error "VIO input $i missing"}}
proc sample {index} {
    global p
    set value [get_property INPUT_VALUE $p($index)]
    if {![regexp -nocase {^[0-9a-f]+$} $value]} {error "Invalid probe $index value $value"}
    return [expr 0x$value]
}
set start [clock milliseconds]
set last_progress $start
set previous {}
set base {}
set last_report -10000
while {1} {
    refresh_hw_vio $vio
    set now [clock milliseconds]
    set elapsed [expr {$now - $start}]
    set calibrated [sample 0]
    set passes [sample 1]
    set failure [sample 2]
    if {$failure} {
        error [format "DDR3L FAIL flags=%x byte_address=%07x expected=%s observed=%s" $failure [sample 3] [get_property INPUT_VALUE $p(4)] [get_property INPUT_VALUE $p(5)]]
    }
    if {!$calibrated && ($base ne "" || $elapsed > 10000)} {error "DDR calibration absent or lost"}
    if {$calibrated && $base eq ""} {set base $passes; set base_time $now}
    if {$base ne "" && $passes < $base} {error "Sweep counter reset"}
    set current [list $passes [sample 6] [sample 7]]
    if {$current ne $previous} {set previous $current; set last_progress $now}
    if {$now - $last_progress > 10000} {error "DDR traffic stalled at $current"}
    if {$elapsed - $last_report >= 10000} {
        puts [format "DDR_SAMPLE elapsed_ms=%d calib=%d passes=%u errors=%x reading=%d byte_address=0x%07x" $elapsed $calibrated $passes $failure [lindex $current 1] [lindex $current 2]]
        set last_report $elapsed
    }
    if {$base ne "" && $now - $base_time >= 1000*$duration && $passes-$base >= 2} {break}
    if {$elapsed > 1000*$duration + 30000} {error "Too few complete sweeps"}
    after 500
}
# Exclude the possibly partial pass already underway at the first sample.
set complete [expr {$passes - $base - 1}]
set bytes [expr {wide($complete)*268435456}]
puts "DDR3L SUSTAINED PASS elapsed_ms=[expr {$now-$base_time}] baseline=$base final=$passes complete_sweeps_at_least=$complete written_bytes_at_least=$bytes verified_bytes_at_least=$bytes error_flags=$failure"
