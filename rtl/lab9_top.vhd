-- Lab 9: thu rieng Controller
--   SW1..SW0 : Op        SW7..SW2 : Funct[5:0]
--   LD0 RegWrite  LD1 MemWrite  LD2 ALUSrc  LD3 MemtoReg  LD4 PCSrc
--   LD6..LD5 ALUControl         LD7 ImmSrc(1)
--   BTNC : xung nhip tay (chot co)   BTNR : reset
--   BTNU : giu de doi Cond tu AL sang EQ (thu thuc thi co dieu kien)
-- ALUFlags gia lap = 0100 (Z = 1), Rd = 0.
library ieee;
use ieee.std_logic_1164.all;

entity lab9_top is
  generic (DEBOUNCE_CYCLES : positive := 1_000_000);
  port (
    clk              : in  std_logic;
    btnc, btnr, btnu : in  std_logic;
    sw               : in  std_logic_vector(7 downto 0);
    led              : out std_logic_vector(7 downto 0)
  );
end entity;

architecture structural of lab9_top is
  signal clk_step             : std_logic;
  signal instr                : std_logic_vector(31 downto 12);
  signal cond                 : std_logic_vector(3 downto 0);
  signal imm_src, alu_control : std_logic_vector(1 downto 0);
begin
  u_step : entity work.step_clock generic map (DEBOUNCE_CYCLES)
    port map (clk_in => clk, btn => btnc, clk_step => clk_step);

  cond  <= "0000" when btnu = '1' else "1110";
  instr <= cond & sw(1 downto 0) & sw(7 downto 2) & x"00";

  u_ctl : entity work.controller
    port map (clk => clk_step, reset => btnr, instr => instr, alu_flags => "0100",
              pc_src => led(4), reg_write => led(0), mem_write => led(1),
              memto_reg => led(3), alu_src => led(2), reg_src => open,
              imm_src => imm_src, alu_control => alu_control);

  led(6 downto 5) <= alu_control;
  led(7)          <= imm_src(1);
end architecture;
