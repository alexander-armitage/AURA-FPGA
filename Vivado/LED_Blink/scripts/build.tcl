set root [file dirname [file dirname [file normalize [info script]]]]
set out [file join $root build]
if {[file exists $out]} {error "Move $out aside before a clean build"}
set rtl [file join $root sources LED_Blink.v]
set xdc [file join $root constraints Simple_Constraints.xdc]
create_project LED_Blink $out -part xc7a35tftg256-2
add_files -norecurse $rtl
add_files -fileset constrs_1 -norecurse $xdc
set_property top LED_Blink [current_fileset]
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property STATUS [get_runs impl_1]] ne "write_bitstream Complete!"} {error "Implementation failed"}
puts "LED bitstream: [get_property DIRECTORY [get_runs impl_1]]/LED_Blink.bit"
