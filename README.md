# CPU ARM 32 bit đơn chu kỳ trên ZedBoard

Đồ án mô tả bằng VHDL một CPU thực hiện tập lệnh ARM rút gọn trên FPGA **XC7Z020-CLG484-1**. CPU chạy ở 50 MHz, tạo mảng tám phần tử, tính tổng, đếm phần tử ≥ 15 và lưu kết quả vào RAM. Ba công tắc chọn giá trị hiển thị trên tám LED.

**Thử nhanh sau khi nạp board** — Nhấn rồi thả BTNC. Gạt SW2–SW0 sang `101` để xem tổng **124** (`01111100`), rồi sang `110` để xem số lượng **4** (`00000100`).

[Kiến trúc](#arch) · [Chương trình](#program) · [Mô phỏng](#sim) · [Nạp ZedBoard](#board) · [Bảng LED](#led) · [Timing](#timing) · [Xử lý lỗi](#debug)

<a id="arch"></a>
## 1. Kiến trúc CPU

```mermaid
flowchart TB
    CLK["Clock 100 MHz"] --> DIV["clk_gen / 2 + BUFG"]
    DIV --> CPUCLK["Clock CPU 50 MHz"]
    BTN["BTNC"] --> SY["sync2"]
    SW["SW7–SW0"] --> SS["sync2"]
    subgraph SYS["arm_system"]
        ROM["IMEM · 64 × 32 bit"]
        subgraph CORE["arm"]
            CTRL["Controller"]
            DP["Datapath"]
            CTRL -->|Điều khiển| DP
            DP -->|ALUFlags| CTRL
        end
        DP -->|PC| ROM
        ROM -->|Instr| DP
        ROM -->|Cond, Op, Funct, Rd| CTRL
        DP -->|ALUResult| DEC["Giải mã địa chỉ"]
        CTRL -->|MemWrite| DEC
        DEC -->|ram_we| RAM["DMEM · 64 × 32 bit"]
        DP -->|Địa chỉ và WriteData| RAM
        DEC -->|led_we| L["Thanh ghi LED"]
        DP -->|8 bit thấp của WriteData| L
        RAM --> M["MUX dữ liệu đọc"]
        DEC -->|Chọn nguồn| M
        L --> M
        M -->|ReadData| DP
    end
    CPUCLK -.-> SYS
    SY -->|Reset| SYS
    SS --> M
    L --> OUT["LD7–LD0"]
```

[zed_top.vhd](rtl/zed_top.vhd) chia clock 100 MHz xuống 50 MHz và đồng bộ nút nhấn, công tắc qua hai tầng flip-flop. [arm_system.vhd](rtl/arm_system.vhd) nối lõi CPU với hai bộ nhớ và giải mã địa chỉ I/O. [arm.vhd](rtl/arm.vhd) ghép Controller với Datapath.

### Đường đi của một lệnh

```mermaid
flowchart LR
    PC["PC"] --> IM["IMEM"]
    IM -->|Rn, Rm, Rd| RF["Register File"]
    IM --> EX["Extend"]
    RF -->|RD1| ALU["ALU"]
    RF -->|RD2| B["MUX ALUSrc"]
    EX -->|ExtImm| B
    B -->|SrcB| ALU
    ALU -->|Địa chỉ| MEM["DMEM / I/O"]
    RF -->|RD2 = WriteData| MEM
    ALU -->|ALUResult| W["MUX MemtoReg"]
    MEM -->|ReadData| W
    W -->|WD3| RF
    W -->|Result| P["MUX PCSrc"]
    PC --> P4["PC + 4"]
    P4 --> P
    P4 --> P8["Cộng thêm 4"]
    P8 -->|R15| RF
    P -->|PCNext| PC
```

Một chu kỳ CPU dài **20 ns**. IMEM, các cổng đọc thanh ghi và DMEM đọc tổ hợp. Trong lúc ALU tính kết quả, bộ cộng riêng tính PC+4. Tại cạnh lên, mạch cập nhật PC và chốt các giá trị được cho phép ghi.

- **PC và R15** — PC thường tăng 4 byte. Đọc R15 trả về PC+8. Lệnh nhảy hoặc lệnh ghi R15 có thể chọn Result làm PC tiếp theo.
- **Register File** — R0–R14 là các thanh ghi 32 bit. Chương trình dùng `SUB R0,R15,R15` để tạo số 0. R0 vẫn có thể ghi được.
- **Bộ nhớ** — IMEM và DMEM mỗi khối có 64 từ, tương đương 256 byte. Địa chỉ byte 84 chọn `ram(21)` vì mạch lấy `A(7 downto 2)`.
- **Reset** — PC và cờ về 0. LED được xóa ở cạnh lên. Register File và DMEM không có cổng xóa toàn bộ khi nhấn BTNC.

### Giải mã và điều khiển

[Controller](rtl/controller.vhd) tách trường lệnh cho [Decoder](rtl/decoder.vhd) và [CondLogic](rtl/condlogic.vhd). Bảng dưới thể hiện lệnh thỏa điều kiện, reset bằng 0 và thanh ghi đích thông thường.

| Lệnh | RegSrc | ImmSrc | ALUSrc | ALUControl | RegWrite | MemWrite | MemtoReg | PCSrc |
|---|---|---|---|---|---|---|---|---|
| ADD thanh ghi | 00 | 00 | 0 | 00 | 1 | 0 | 0 | 0 |
| SUB tức thời | 00 | 00 | 1 | 01 | 1 | 0 | 0 | 0 |
| AND thanh ghi | 00 | 00 | 0 | 10 | 1 | 0 | 0 | 0 |
| ORR thanh ghi | 00 | 00 | 0 | 11 | 1 | 0 | 0 | 0 |
| LDR | 00 | 01 | 1 | 00 | 1 | 0 | 1 | 0 |
| STR | 10 | 01 | 1 | 00 | 0 | 1 | 0 | 0 |
| B | 01 | 10 | 1 | 00 | 0 | 0 | 0 | 1 |

`RegSrc[0]` chọn Rn hoặc R15. `RegSrc[1]` chọn Rm hoặc Rd. Với STR, RD2 mang dữ liệu cần ghi, còn ALU cộng thanh ghi cơ sở với độ lệch. Với LDR, MUX MemtoReg chuyển ReadData về thanh ghi đích.

ALU tạo bốn cờ N (âm), Z (bằng 0), C (nhớ hoặc trừ không mượn), V (tràn có dấu). ADDS và SUBS cập nhật cả bốn cờ. ANDS và ORRS chỉ cập nhật N, Z. [Condition Check](rtl/condcheck.vhd) xét **cờ đã lưu**. Khi điều kiện sai, CPU đi tiếp PC+4 và chặn ghi thanh ghi, bộ nhớ, cờ.

Thiết kế hỗ trợ toán hạng thanh ghi không dịch, hằng số tính toán 8 bit không xoay, LDR/STR với độ lệch dương 12 bit và nhánh dùng độ lệch 24 bit có dấu nhân 4. Mạch chỉ giải mã một phần địa chỉ, nên chương trình cần dùng đúng vùng nhớ và địa chỉ căn hàng 4 byte.

<a id="program"></a>
## 2. Chương trình chạy trên CPU

Xem [Assembly](asm/program.s), [mã máy IMEM](asm/program.dat) và [bảng đối chiếu lệnh](asm/program.lst). PC trong bảng tính bằng byte, hệ thập phân.

| PC | Giai đoạn | Kết quả |
|---|---|---|
| 0–52 | Khởi tạo và kiểm tra ALU | Dùng 12 và 10, lưu 5 kết quả ở 0x40–0x50 |
| 56–84 | FILL | Tạo mảng 5, 8, 11, 14, 17, 20, 23, 26 ở các địa chỉ 0, 4, …, 28 |
| 88–136 | SUM | R7 = 124, R9 = 4. Ghi lần lượt vào 0x54 và 0x58 |
| 140–152 | Ghi R15 | Nhảy từ 144 đến 152, bỏ qua lệnh gán 0xFF, lưu 0xA5 tại 0x5C |
| 156–180 | SHOW | Liên tục đọc công tắc và xuất kết quả đã chọn |

Trong FILL, R5 tăng 3 để tạo giá trị tiếp theo, R4 tăng 4 để trỏ tới từ nhớ tiếp theo. Trong SUM, hai lệnh SUBS phục vụ hai quyết định khác nhau.

```asm
SUM:    LDR   R5, [R4, #0]
        ADD   R7, R7, R5
        SUBS  R8, R5, #15
        ADDGE R9, R9, #1
        ADD   R4, R4, #4
        SUBS  R6, R6, #1
        BNE   SUM
```

ADDGE kiểm tra `N = V` sau khi trừ 15. Các phần tử 17, 20, 23, 26 làm R9 tăng. BNE kiểm tra `Z = 0` sau khi giảm R6, nên vòng lặp kết thúc sau tám lần.

<a id="sim"></a>
## 3. Chạy mô phỏng bằng Vivado

Dùng Vivado 2022.2 có hỗ trợ Zynq-7000. Mô phỏng chức năng không cần kết nối board. Ví dụ dưới đây dùng Windows và thư mục ngắn, không dấu, có quyền ghi.

**Bước 1.** Mở PowerShell tại thư mục muốn lưu mã nguồn, ví dụ `C:/FPGA`.

```powershell
git clone https://github.com/haiddt0330/arm-single-cycle-zedboard.git
```

**Bước 2.** Mở Vivado, chọn **Tcl Console**, thay đường dẫn theo máy và chạy từ thư mục chứa README.

```tcl
cd C:/FPGA/arm-single-cycle-zedboard
source scripts/create_project.tcl
```

Script tạo `build/vivado/arm_sc.xpr`, tạo đường dẫn tuyệt đối đến file mã máy và chọn VHDL 2008. Script dùng `create_project -force`. Những lần sau, mở trực tiếp file XPR để giữ thiết lập project. Nếu di chuyển thư mục, cần cập nhật lại đường dẫn mã máy.

**Bước 3.** Chạy [tb_cpu](sim/tb_cpu.vhd) trong Tcl Console.

```tcl
source scripts/sim_behav.tcl
```

Trong cửa sổ Wave, chọn **Zoom Fit**. Đặt `pc`, `alu_result`, `write_data` ở **Radix → Unsigned Decimal** và `instr` ở **Hexadecimal**. Tìm các thời điểm `mem_write = 1`. Testbench lấy mẫu ở cạnh xuống trước cạnh lên chốt dữ liệu.

| Thời điểm | alu_result (địa chỉ) | write_data | Ý nghĩa |
|---:|---:|---:|---|
| 1130 ns | 28 | 26 | Phần tử cuối mảng |
| 2430 ns | 84 | 124 | Tổng mảng |
| 2450 ns | 88 | 4 | Số phần tử ≥ 15 |
| 2510 ns | 92 | 165 | Kiểm tra R15 |
| 2630 ns | 1024 | 124 | Ghi LED với SW = 101 |

Kết quả mong đợi trong Tcl Console ở 2650 ns sau 17 giao dịch ghi được kiểm tra

```text
TB_CPU: PASS, chu ky toi lan ghi LED dau tien = 128
```

**Bước 4.** Chạy [tb_zed_top](sim/tb_zed_top.vhd) để kiểm tra cả tám lựa chọn SW và thao tác reset khi CPU đang chạy.

```tcl
close_sim
set_property top tb_zed_top [get_filesets sim_1]
update_compile_order -fileset sim_1
launch_simulation -mode behavioral
```

Project đặt thời gian chạy là `all`. Nếu mô phỏng dừng sớm, chọn **Run All**. Quan sát `clk`, `btnc`, `sw`, `led`. Testbench tự thay đổi SW. Tại 10503 ns kiểm tra LED = 0x7C, tại 12503 ns kiểm tra LED = 0xA5. Dòng cuối mong đợi là `TB_ZED_TOP: PASS` tại 17703 ns.

Có thể chọn testbench thủ công trong **Sources → Simulation Sources → Set as Top**, sau đó **Run Simulation → Run Behavioral Simulation**. Khi cần xem CPU bên trong, chọn Scope `tb_cpu → dut → u_cpu → u_datapath`, thêm các tín hiệu cần xem bằng **Add to Wave Window**, rồi **Restart → Run All**.

<a id="board"></a>
## 4. Build và nạp ZedBoard

1. Kiểm tra **Design Top** là `zed_top`, chip `xc7z020clg484-1` và file ràng buộc [zedboard.xdc](xdc/zedboard.xdc). XDC dùng LVCMOS18 cho nút và công tắc. Kiểm tra VADJ của board phù hợp trước khi nạp.
2. Đóng mô phỏng nếu đang mở. Trong Tcl Console của project, chạy các lệnh bên dưới. Script sẽ chạy lại synthesis và implementation, tạo bitstream và báo cáo.
3. Kết nối cáp dữ liệu USB vào cổng **PROG**, cấp nguồn và bật board.
4. Chọn **Open Hardware Manager → Open Target → Auto Connect**. Chọn đúng thiết bị XC7Z020, nhấn **Program Device**, chọn `build/zed_top.bit` và nhấn **Program**.
5. Kiểm tra đèn DONE, nhấn rồi thả **BTNC**. CPU tự chạy. Đổi SW2–SW0 để kiểm tra các kết quả bên dưới.

```tcl
cd C:/FPGA/arm-single-cycle-zedboard
set TOP zed_top
source scripts/build.tcl
```

<a id="led"></a>
## 5. Đối chiếu công tắc và LED

Đọc từ **SW2 đến SW0** và **LD7 đến LD0** theo nhãn in trên board. Bit 1 tương ứng LED sáng. Ví dụ `00010110` nghĩa là LD4, LD2 và LD1 sáng.

| SW2–SW0 | Phép kiểm tra | Địa chỉ RAM | Thập phân | Hex | LD7–LD0 |
|---|---|---|---:|---|---|
| 000 | 12 + 10 | 0x40 | 22 | 0x16 | 00010110 |
| 001 | 12 − 10 | 0x44 | 2 | 0x02 | 00000010 |
| 010 | 12 AND 10 | 0x48 | 8 | 0x08 | 00001000 |
| 011 | 12 ORR 10 | 0x4C | 14 | 0x0E | 00001110 |
| 100 | (12 AND 6) ORR 0x51 | 0x50 | 85 | 0x55 | 01010101 |
| 101 | Tổng mảng | 0x54 | 124 | 0x7C | 01111100 |
| 110 | Đếm phần tử ≥ 15 | 0x58 | 4 | 0x04 | 00000100 |
| 111 | Ghi R15 để nhảy | 0x5C | 165 | 0xA5 | 10100101 |

**Vì sao 111 cho ra 165?** Vòng SHOW đọc SW tại 0x404, giữ ba bit thấp bằng AND với 7, rồi cộng đôi hai lần để nhân chỉ số với 4. Địa chỉ đọc là `0x40 + 7 × 4 = 0x5C`. CPU lấy 165 từ RAM và ghi đến 0x400. Thanh ghi LED giữ tám bit thấp, nên LD7, LD5, LD2 và LD0 sáng.

<a id="timing"></a>
## 6. Kết quả kiểm chứng

| Hạng mục | Kết quả với Vivado 2022.2 |
|---|---|
| XSim behavioral | tb_cpu PASS, tb_zed_top PASS |
| Synthesis và implementation | Đã tạo bitstream cho zed_top |
| Tài nguyên | 308 Slice LUTs, 69 Slice Registers, 0 BRAM, 0 DSP |
| Timing sau định tuyến | WNS +7,212 ns, WHS +0,082 ns tại clock CPU 50 MHz |
| Fmax ước tính từ slack | 78,20 MHz; chưa xác nhận vận hành tại tần số này |

Các báo cáo được tạo tại `build/reports/zed_top/`. Kết quả LED trong bảng là kết quả mô phỏng chức năng. Chưa xác nhận trên board thật hoặc bằng mô phỏng timing sau triển khai.

Để chạy mô phỏng timing sau khi build, đóng mô phỏng hiện hành, giữ project mở và chạy `source scripts/sim_timing.tcl`. Script sử dụng tb_zed_top. Kiểm tra thông báo PASS và các cảnh báo timing trong Tcl Console.

<a id="debug"></a>
## 7. Xử lý lỗi thường gặp

| Hiện tượng | Cách kiểm tra |
|---|---|
| Không tìm thấy file Tcl | Gõ `pwd` trong Tcl Console. Thư mục hiện tại phải chứa `scripts/`, `rtl/` và `asm/`. |
| IMEM không mở được file | Kiểm tra đường dẫn trong `build/gen/prog_path_pkg.vhd`. Mỗi file DAT cần 64 dòng, mỗi dòng 8 chữ số Hex. |
| Waveform chỉ chạy tới 1000 ns | Chọn Run All rồi Zoom Fit. Kiểm tra đúng Simulation Top. |
| Thấy 7C thay vì 124 | Đổi Radix sang Unsigned Decimal. Hai giá trị biểu diễn cùng một số. |
| LED hiển thị PC hoặc BTNC chạy từng bước | Kiểm tra lại bitstream. Chế độ này thuộc lab10_top. Đồ án dùng zed_top. |
| Hardware Manager không thấy thiết bị | Kiểm tra nguồn, cổng PROG, cáp USB dữ liệu và driver JTAG. |
| Đổi chương trình rồi testbench báo lỗi | Cập nhật mã máy và các giá trị mong đợi trong cả hai testbench. |

## 8. Thay chương trình và chạy các lab riêng

Sửa [asm/program.s](asm/program.s), sau đó chạy từ thư mục gốc với Python 3.

```powershell
cd asm
python assembler.py program.s program.dat
```

Chạy lại mô phỏng sau khi đổi mã máy. Muốn cập nhật chương trình trong ROM trên FPGA, build và nạp lại bitstream. Các file build và log được tạo cục bộ.

| Mục đích | Design Top | Testbench |
|---|---|---|
| Lab 8 · Datapath | lab8_top | tb_alu, tb_regfile_extend, tb_datapath |
| Lab 9 · Controller | lab9_top | tb_controller |
| Lab 10 · Chương trình giáo trình | lab10_top | tb_memfile |
| Kiểm tra các top lab | Theo lab | tb_lab_tops |
| Đồ án cuối kỳ | zed_top | tb_cpu, tb_zed_top |

Để build riêng một lab, đặt `set TOP lab10_top` hoặc tên top tương ứng trước khi chạy `source scripts/build.tcl`. Lab 10 sử dụng [memfile.dat](asm/memfile.dat). Khi quay về đồ án, đặt lại `set TOP zed_top` và build lại.
