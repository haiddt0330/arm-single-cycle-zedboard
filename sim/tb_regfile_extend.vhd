-- Lab 8, Problem 1: kiem tra rieng Register File va Extend
library ieee;
use ieee.std_logic_1164.all;

entity tb_regfile_extend is
end entity;

architecture sim of tb_regfile_extend is
  signal clk, we3                : std_logic := '0';
  signal ra1, ra2, wa3           : std_logic_vector(3 downto 0) := "0000";
  signal wd3, rd1, rd2           : std_logic_vector(31 downto 0) := (others => '0');
  signal r15                     : std_logic_vector(31 downto 0) := x"00000108";
  signal field                   : std_logic_vector(23 downto 0) := (others => '0');
  signal imm_src                 : std_logic_vector(1 downto 0) := "00";
  signal ext_imm                 : std_logic_vector(31 downto 0);
begin
  u_rf : entity work.regfile
    port map (clk => clk, we3 => we3, ra1 => ra1, ra2 => ra2, wa3 => wa3, wd3 => wd3,
              r15 => r15, rd1 => rd1, rd2 => rd2, dbg_ra => "0000", dbg_rd => open);
  u_ext : entity work.extend
    port map (instr => field, imm_src => imm_src, ext_imm => ext_imm);

  process
    procedure tick is
    begin
      wait for 5 ns; clk <= '1'; wait for 5 ns; clk <= '0';
    end procedure;
  begin
    we3 <= '1';
    wa3 <= x"3"; wd3 <= x"DEADBEEF"; tick;
    wa3 <= x"E"; wd3 <= x"0000002A"; tick;
    wa3 <= x"F"; wd3 <= x"FFFFFFFF"; tick;  -- ghi R15 phai bi bo qua
    we3 <= '0';
    wa3 <= x"3"; wd3 <= x"00000000"; tick;  -- WE3 = 0: khong doi
    ra1 <= x"3"; ra2 <= x"E"; wait for 1 ns;
    assert rd1 = x"DEADBEEF" and rd2 = x"0000002A" report "Doc/ghi SAI" severity failure;
    ra1 <= x"F"; ra2 <= x"F"; wait for 1 ns;
    assert rd1 = x"00000108" and rd2 = x"00000108" report "R15 SAI" severity failure;

    field <= x"FFFFFF";
    imm_src <= "00"; wait for 1 ns; assert ext_imm = x"000000FF" report "imm8 SAI" severity failure;
    imm_src <= "01"; wait for 1 ns; assert ext_imm = x"00000FFF" report "imm12 SAI" severity failure;
    imm_src <= "10"; wait for 1 ns; assert ext_imm = x"FFFFFFFC" report "imm24 am SAI" severity failure;
    field <= x"000003";
    wait for 1 ns; assert ext_imm = x"0000000C" report "imm24 duong SAI" severity failure;
    report "TB_REGFILE_EXTEND: PASS";
    wait;
  end process;
end architecture;
