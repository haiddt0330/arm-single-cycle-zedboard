# Mo phong chuc nang va hien dang song (chay sau create_project.tcl)
set_property top tb_cpu [get_filesets sim_1]
update_compile_order -fileset sim_1
launch_simulation
restart
set rf /tb_cpu/dut/u_cpu/u_datapath/u_rf
add_wave_divider "CPU"
add_wave -radix hex /tb_cpu/clk /tb_cpu/reset /tb_cpu/pc /tb_cpu/instr
add_wave_divider "Thanh ghi"
add_wave -radix hex $rf/ra1 $rf/ra2 $rf/rd1 $rf/rd2 $rf/we3 $rf/wa3 $rf/wd3 $rf/regs
add_wave_divider "ALU va bo nho"
add_wave -radix hex /tb_cpu/alu_result /tb_cpu/mem_write /tb_cpu/write_data /tb_cpu/dut/u_dmem/ram /tb_cpu/led
run all
