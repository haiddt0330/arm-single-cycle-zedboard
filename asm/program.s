@ Chuong trinh kiem thu CPU ARM don chu ky
@ Bo nho: 0x00-0x1F mang A[8], 0x40-0x5C bang ket qua, 0x400 LED, 0x404 SW

        SUB   R0, R15, R15        @ R0 = 0, kiem tra doc R15
        ADD   R1, R0, #12         @ R1 = 0x0C
        ADD   R2, R0, #10         @ R2 = 0x0A

@ --- 1. So hoc va logic ---
        ADD   R3, R1, R2          @ 0x16
        STR   R3, [R0, #0x40]     @ KQ0 = 0x16
        SUB   R3, R1, R2          @ 0x02
        STR   R3, [R0, #0x44]     @ KQ1 = 0x02
        AND   R3, R1, R2          @ 0x08
        STR   R3, [R0, #0x48]     @ KQ2 = 0x08
        ORR   R3, R1, R2          @ 0x0E
        STR   R3, [R0, #0x4C]     @ KQ3 = 0x0E
        AND   R3, R1, #6          @ 0x04
        ORR   R3, R3, #0x51       @ 0x55
        STR   R3, [R0, #0x50]     @ KQ4 = 0x55

@ --- 2. Ghi mang A[i] = 5 + 3i, i = 0..7 ---
        ADD   R4, R0, #0          @ con tro
        ADD   R5, R0, #5          @ gia tri
        ADD   R6, R0, #8          @ bien dem
FILL:   STR   R5, [R4, #0]
        ADD   R5, R5, #3
        ADD   R4, R4, #4
        SUBS  R6, R6, #1
        BNE   FILL

@ --- 3. Doc mang: tinh tong va dem so phan tu >= 15 ---
        ADD   R4, R0, #0
        ADD   R6, R0, #8
        ADD   R7, R0, #0          @ tong
        ADD   R9, R0, #0          @ so phan tu >= 15
SUM:    LDR   R5, [R4, #0]
        ADD   R7, R7, R5
        SUBS  R8, R5, #15
        ADDGE R9, R9, #1          @ lenh thuc thi co dieu kien
        ADD   R4, R4, #4
        SUBS  R6, R6, #1
        BNE   SUM
        STR   R7, [R0, #0x54]     @ KQ5 = 124 = 0x7C
        STR   R9, [R0, #0x58]     @ KQ6 = 4

@ --- 4. Ghi R15: nhay qua mot lenh ---
        ADD   R10, R0, #0xA5
        ADD   R15, R15, #0        @ PC = PC + 8
        ADD   R10, R0, #0xFF      @ phai bi bo qua
        STR   R10, [R0, #0x5C]    @ KQ7 = 0xA5

@ --- 5. Lap vo han: SW[2:0] chon ket qua hien ra LED ---
SHOW:   LDR   R1, [R0, #0x404]
        AND   R1, R1, #7
        ADD   R1, R1, R1
        ADD   R1, R1, R1          @ chi so x 4
        LDR   R2, [R1, #0x40]
        STR   R2, [R0, #0x400]
        B     SHOW
