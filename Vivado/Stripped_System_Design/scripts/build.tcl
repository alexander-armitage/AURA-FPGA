# Vivado batch build. Work on a copy so upgrades never rewrite the sources.
set here [file dirname [file dirname [file normalize [info script]]]]
set out [file join $here build]
if {[file exists $out]} {error "Move $out aside before a clean build"}
file mkdir $out
file copy [file join $here sources] [file join $out sources]
create_project stripped [file join $out project] -part xc7a35tftg256-2
set bd [file join $out sources sources_1 bd System System.bd]
add_files -norecurse $bd
add_files -fileset constrs_1 [file join $here constraints Stripped_System.xdc]
open_bd_design $bd
validate_bd_design
generate_target all [get_files $bd]
add_files -norecurse [make_wrapper -files [get_files $bd] -top]
set_property top System_wrapper [current_fileset]
update_compile_order -fileset sources_1
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property STATUS [get_runs impl_1]] ne "write_bitstream Complete!"} {error "Bitstream generation failed"}
open_run impl_1
report_timing_summary -file [file join $out timing.rpt]
write_hw_platform -fixed -include_bit -force -file [file join $out System.xsa]
set bit [file join [get_property DIRECTORY [get_runs impl_1]] System_wrapper.bit]
file copy $bit [file join $out System.bit]
puts "Linux hardware outputs: $out/System.bit and $out/System.xsa"
