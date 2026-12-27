# CPU ARM đơn chu kỳ trên ZedBoard (VHDL)

## Cấu trúc
    zed_top                 (đồ án: chạy 50 MHz, chọn kết quả bằng SW)
    ├── clk_gen, sync2
    └── arm_system          giải mã địa chỉ, thanh ghi LED
        ├── arm
        │   ├── controller
        │   │   ├── decoder:   main_decoder, alu_decoder, pc_logic
        │   │   └── condlogic: condcheck, thanh ghi cờ
        │   └── datapath:      pc_reg, adder, mux2, regfile, extend, alu
        ├── imem            64 x 32 bit
        └── dmem            64 x 32 bit

## Theo từng lab
| Lab | Mã chính | Testbench | Mạch thử trên board |
|-----|----------|-----------|---------------------|
| 8  | datapath, regfile, extend | tb_regfile_extend, tb_datapath | lab8_top |
| 9  | controller, decoder, condlogic | tb_controller | lab9_top |
| 10 | arm, arm_system, asm/memfile.dat | tb_memfile | lab10_top |

Build mạch thử: `set TOP lab10_top ; source scripts/build.tcl`
(thay bằng `lab8_top` hoặc `lab9_top`).

Nút và công tắc:
- **lab8_top:** SW3..0 chọn thanh ghi, SW7..4 hằng số, LD = Rn + imm.
  BTNC là xung nhịp (ghi Rn = Rn + imm), BTNR reset PC.
- **lab9_top:** SW1..0 = Op, SW7..2 = Funct. LD0 RegWrite, LD1 MemWrite,
  LD2 ALUSrc, LD3 MemtoReg, LD4 PCSrc, LD6..5 ALUControl, LD7 ImmSrc(1).
  BTNC chốt cờ, BTNR reset, giữ BTNU để Cond = EQ (ALUFlags giả lập Z = 1).
- **lab10_top:** SW7 reset, BTNC chạy 1 lệnh, LD = PC[7:0].
  Giữ BTNU để xem R0..R7 chọn bằng SW2..0.

memfile.s là chương trình kiểm thử của giáo trình. Nếu giảng viên phát
memfile.dat riêng thì chép đè vào `asm/` (đủ 64 dòng, thêm 00000000).

## Cách chạy (Vivado trên Windows hoặc Linux)
Đặt thư mục ở đường dẫn không dấu, không khoảng trắng. Trong Tcl Console:

    cd C:/duong_dan/arm_single_cycle
    source scripts/create_project.tcl
    source scripts/sim_behav.tcl      ;# dạng sóng mô phỏng chức năng
    close_sim
    source scripts/build.tcl          ;# synth, P&R, bitstream, báo cáo
    source scripts/sim_timing.tcl     ;# post-implementation timing

- RTL Schematic: Open Elaborated Design > Schematic, chuột phải > Save as PDF.
- Nạp mạch: cắm cáp vào cổng PROG, Open Hardware Manager > Auto Connect >
  Program Device > `build/zed_top.bit`. Đèn DONE sáng là nạp xong.
- Đổi chương trình: sửa `asm/program.s`, chạy
  `python assembler.py program.s program.dat` trong `asm/`, rồi build lại.
  Testbench đang so với chương trình gốc nên phải sửa giá trị mong đợi theo.

## Kịch bản kiểm thử trên board
BTNC là reset. SW2..SW0 chọn kết quả, LD7..LD0 hiển thị:

| SW2..0 | Phép kiểm tra            | Hex | LD7..LD0 |
|--------|--------------------------|-----|----------|
| 000    | ADD 12 + 10              | 16  | 00010110 |
| 001    | SUB 12 - 10              | 02  | 00000010 |
| 010    | AND 12, 10               | 08  | 00001000 |
| 011    | ORR 12, 10               | 0E  | 00001110 |
| 100    | (12 AND 6) ORR 0x51      | 55  | 01010101 |
| 101    | Tổng mảng 5,8,...,26     | 7C  | 01111100 |
| 110    | Số phần tử >= 15         | 04  | 00000100 |
| 111    | Ghi R15 (nhảy qua lệnh)  | A5  | 10100101 |

## Giao diện điều khiển
Main Decoder:

| Lệnh   | Op | I | L | Branch | MemtoReg | MemW | ALUSrc | ImmSrc | RegW | RegSrc | ALUOp |
|--------|----|---|---|--------|----------|------|--------|--------|------|--------|-------|
| DP reg | 00 | 0 | - | 0 | 0 | 0 | 0 | 00 | 1 | 00 | 1 |
| DP imm | 00 | 1 | - | 0 | 0 | 0 | 1 | 00 | 1 | 00 | 1 |
| STR    | 01 | - | 0 | 0 | 0 | 1 | 1 | 01 | 0 | 10 | 0 |
| LDR    | 01 | - | 1 | 0 | 1 | 0 | 1 | 01 | 1 | 00 | 0 |
| B      | 10 | - | - | 1 | 0 | 0 | 1 | 10 | 0 | 01 | 0 |

ALU Decoder (khi ALUOp = 0: ALUControl = 00, FlagW = 00):

| Lệnh | cmd  | ALUControl | FlagW khi S=1 |
|------|------|------------|---------------|
| ADD  | 0100 | 00 | 11 (NZCV) |
| SUB  | 0010 | 01 | 11 (NZCV) |
| AND  | 0000 | 10 | 10 (NZ)   |
| ORR  | 1100 | 11 | 10 (NZ)   |

PC Logic: PCS = Branch OR (Rd = 15 AND RegW). PCSrc = PCS AND CondEx.

## Phạm vi và lựa chọn thiết kế
- Ngoài 7 lệnh bắt buộc còn có bit S và trường điều kiện (BNE, ADDGE, ...)
  để viết được vòng lặp.
- Không hỗ trợ dịch bit, xoay hằng số (tức thì DP chỉ 0..255), offset âm.
- CPU chạy 50 MHz để chừa dư thời gian; Fmax thực lấy từ `build/reports/fmax.txt`.
- IMEM/DMEM đọc tổ hợp (yêu cầu của đơn chu kỳ) nên không dùng BRAM.
- Địa chỉ: 0x000-0x0FF DMEM, 0x400 LED, 0x404 SW.

## Đã kiểm chứng và chưa kiểm chứng
Đã làm (GHDL, không phải Vivado):
- 8 testbench trong sim/ đều PASS (mô phỏng chức năng).
- 500 chương trình ngẫu nhiên cho kết quả ghi bộ nhớ khớp mô hình ARM (Unicorn).
- Mã máy của chương trình kiểm thử khớp GNU assembler.

Kiểm tra với Vivado 2022.2 trên XC7Z020-CLG484-1
- XSim behavioral — tb_cpu PASS tại 2650 ns và tb_zed_top PASS tại 17703 ns.
- Đã tổng hợp, triển khai và tạo bitstream cho zed_top. Thiết kế dùng 308 LUT và 69 Slice Registers.
- Clock CPU 50 MHz, WNS +7,212 ns và WHS +0,082 ns.
- Chưa xác nhận mô phỏng timing sau triển khai và hoạt động trên board thật.
