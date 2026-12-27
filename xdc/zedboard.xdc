## ZedBoard - XC7Z020CLG484-1

## Xung nhip 100 MHz va xung CPU 50 MHz (chia doi)
set_property PACKAGE_PIN Y9 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -name sys_clk -period 10.000 [get_ports clk]
create_generated_clock -name clk_cpu -source [get_ports clk] -divide_by 2 [get_pins u_clk/div_reg/Q]

## Reset: nut BTNC
set_property PACKAGE_PIN P16 [get_ports btnc]

## Cong tac SW0..SW7
set_property PACKAGE_PIN F22 [get_ports {sw[0]}]
set_property PACKAGE_PIN G22 [get_ports {sw[1]}]
set_property PACKAGE_PIN H22 [get_ports {sw[2]}]
set_property PACKAGE_PIN F21 [get_ports {sw[3]}]
set_property PACKAGE_PIN H19 [get_ports {sw[4]}]
set_property PACKAGE_PIN H18 [get_ports {sw[5]}]
set_property PACKAGE_PIN H17 [get_ports {sw[6]}]
set_property PACKAGE_PIN M15 [get_ports {sw[7]}]

## Bank 34/35 dung dien ap Vadj (jumper J18). Neu J18 = 2V5 thi doi thanh LVCMOS25.
set_property IOSTANDARD LVCMOS18 [get_ports {btnc sw[*]}]

## LED LD0..LD7
set_property PACKAGE_PIN T22 [get_ports {led[0]}]
set_property PACKAGE_PIN T21 [get_ports {led[1]}]
set_property PACKAGE_PIN U22 [get_ports {led[2]}]
set_property PACKAGE_PIN U21 [get_ports {led[3]}]
set_property PACKAGE_PIN V22 [get_ports {led[4]}]
set_property PACKAGE_PIN W22 [get_ports {led[5]}]
set_property PACKAGE_PIN U19 [get_ports {led[6]}]
set_property PACKAGE_PIN U14 [get_ports {led[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]

## Nut nhan, cong tac da qua mach dong bo; LED khong co yeu cau thoi gian
set_false_path -from [get_ports {btnc sw[*]}]
set_false_path -to [get_ports {led[*]}]
