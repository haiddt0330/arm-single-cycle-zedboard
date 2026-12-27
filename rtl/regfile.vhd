-- Tap thanh ghi ARM (Lab 8): 15 thanh ghi R0..R14. R15 doc ra = PC + 8.
-- 2 cong doc to hop, 1 cong ghi dong bo suon len, them 1 cong doc de quan sat.
-- Lenh ghi R15 khong ghi vao day ma di qua PCSrc de cap nhat PC.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile is
  port (
    clk      : in  std_logic;
    we3      : in  std_logic;
    ra1, ra2 : in  std_logic_vector(3 downto 0);
    wa3      : in  std_logic_vector(3 downto 0);
    wd3      : in  std_logic_vector(31 downto 0);
    r15      : in  std_logic_vector(31 downto 0);
    rd1, rd2 : out std_logic_vector(31 downto 0);
    dbg_ra   : in  std_logic_vector(3 downto 0);
    dbg_rd   : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of regfile is
  type reg_array is array (0 to 14) of std_logic_vector(31 downto 0);
  signal regs : reg_array := (others => (others => '0'));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we3 = '1' and wa3 /= "1111" then
        regs(to_integer(unsigned(wa3))) <= wd3;
      end if;
    end if;
  end process;

  rd1    <= r15 when ra1    = "1111" else regs(to_integer(unsigned(ra1)));
  rd2    <= r15 when ra2    = "1111" else regs(to_integer(unsigned(ra2)));
  dbg_rd <= r15 when dbg_ra = "1111" else regs(to_integer(unsigned(dbg_ra)));
end architecture;
