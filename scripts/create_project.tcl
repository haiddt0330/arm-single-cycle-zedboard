# Tao project Vivado:  source scripts/create_project.tcl
set root  [file normalize [file join [file dirname [info script]] ..]]
set build $root/build
file mkdir $build/gen

# Ghi duong dan tuyet doi cua program.dat cho IMEM
set f [open $build/gen/prog_path_pkg.vhd w]
puts $f "package prog_path_pkg is"
puts $f "  constant PROG_FILE : string := \"$root/asm/program.dat\";"
puts $f "  constant MEM_FILE  : string := \"$root/asm/memfile.dat\";"
puts $f "end package;"
close $f

create_project -force arm_sc $build/vivado -part xc7z020clg484-1
set_property target_language VHDL [current_project]
set_property simulator_language Mixed [current_project]

set rtl {}
foreach s [glob $root/rtl/*.vhd] {
    if {[file tail $s] ne "prog_path_pkg.vhd"} { lappend rtl $s }
}
add_files -norecurse [concat $rtl [list $build/gen/prog_path_pkg.vhd]]
add_files -fileset constrs_1 -norecurse [glob $root/xdc/*.xdc]
foreach x [get_files -of_objects [get_filesets constrs_1]] {
    set_property is_enabled [expr {[file tail $x] eq "zedboard.xdc"}] $x
}
add_files -fileset sim_1 -norecurse [glob $root/sim/tb_*.vhd]
set_property file_type {VHDL 2008} [get_files *.vhd]
set_property top zed_top [current_fileset]
set_property top tb_cpu [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
