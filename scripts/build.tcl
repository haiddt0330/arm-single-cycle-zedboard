# Tong hop, Place & Route, bitstream va bao cao:  source scripts/build.tcl
# Mac dinh build do an (zed_top). Build mach thu cua lab:
#   set TOP lab10_top ; source scripts/build.tcl      (lab8_top | lab9_top | lab10_top)
set root [file normalize [file join [file dirname [info script]] ..]]
if {[catch {current_project}]} { source $root/scripts/create_project.tcl }
if {![info exists TOP]} { set TOP zed_top }
set xdc [expr {$TOP eq "zed_top" ? "zedboard.xdc" : "[string map {_top {}} $TOP].xdc"}]
foreach x [get_files -of_objects [get_filesets constrs_1]] {
    set_property is_enabled [expr {[file tail $x] eq $xdc}] $x
}
set_property top $TOP [current_fileset]
update_compile_order -fileset sources_1
set rpt $root/build/reports/$TOP
file mkdir $rpt

reset_run synth_1
launch_runs synth_1 -jobs 2
wait_on_run synth_1
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "Implementation loi, xem log" }

open_run impl_1
report_utilization    -file $rpt/utilization.txt
report_timing_summary -file $rpt/timing_summary.txt
if {$TOP eq "zed_top"} {
    set clk [get_clocks clk_cpu]
    report_timing -from $clk -to $clk -max_paths 10 -file $rpt/critical_path.txt
    set slack [get_property SLACK [get_timing_paths -from $clk -to $clk -max_paths 1 -delay_type max]]
    set tmin [expr {20.0 - $slack}]
    set msg [format "WNS(clk_cpu) = %.3f ns\nTmin uoc tinh = %.3f ns\nFmax uoc tinh = %.2f MHz" $slack $tmin [expr {1000.0 / $tmin}]]
    set f [open $rpt/fmax.txt w]; puts $f $msg; close $f
    puts $msg
}
file copy -force [get_property DIRECTORY [get_runs impl_1]]/$TOP.bit $root/build/$TOP.bit
close_design

if {$TOP eq "zed_top"} {
    # Tai nguyen rieng cua CPU
    synth_design -top arm -part xc7z020clg484-1 -mode out_of_context
    report_utilization -file $rpt/utilization_cpu_only.txt
    close_design
    # Lab 9: duong gang cua rieng Controller
    synth_design -top controller -part xc7z020clg484-1 -mode out_of_context
    create_clock -name clk -period 20.000 [get_ports clk]
    set_input_delay 0 -clock clk [get_ports {instr[*] alu_flags[*]}]
    set_output_delay 0 -clock clk [all_outputs]
    report_timing -max_paths 5 -file $rpt/critical_path_controller.txt
    close_design
}
unset TOP
puts "Xong. Bitstream va bao cao trong $root/build"
