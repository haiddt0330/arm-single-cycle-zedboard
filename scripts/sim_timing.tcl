# Post-Implementation Timing Simulation (chay sau build.tcl)
set_property top tb_zed_top [get_filesets sim_1]
update_compile_order -fileset sim_1
launch_simulation -mode post-implementation -type timing
restart
add_wave -radix hex /tb_zed_top/clk /tb_zed_top/btnc /tb_zed_top/sw /tb_zed_top/led
run all
