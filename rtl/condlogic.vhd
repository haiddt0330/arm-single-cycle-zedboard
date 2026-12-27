-- Conditional Logic (Lab 9): thanh ghi co + Condition Check + cong chan
library ieee;
use ieee.std_logic_1164.all;

entity condlogic is
  port (
    clk, reset : in  std_logic;
    cond       : in  std_logic_vector(3 downto 0);
    alu_flags  : in  std_logic_vector(3 downto 0);
    flag_w     : in  std_logic_vector(1 downto 0);  -- (1): NZ, (0): CV
    pcs        : in  std_logic;
    reg_w      : in  std_logic;
    mem_w      : in  std_logic;
    pc_src     : out std_logic;
    reg_write  : out std_logic;
    mem_write  : out std_logic
  );
end entity;

architecture rtl of condlogic is
  signal flags      : std_logic_vector(3 downto 0) := "0000";
  signal flag_write : std_logic_vector(1 downto 0);
  signal cond_ex    : std_logic;
begin
  u_check : entity work.condcheck
    port map (cond => cond, flags => flags, cond_ex => cond_ex);

  flag_write <= flag_w and (cond_ex & cond_ex);

  process (clk, reset)
  begin
    if reset = '1' then
      flags <= "0000";
    elsif rising_edge(clk) then
      if flag_write(1) = '1' then
        flags(3 downto 2) <= alu_flags(3 downto 2);
      end if;
      if flag_write(0) = '1' then
        flags(1 downto 0) <= alu_flags(1 downto 0);
      end if;
    end if;
  end process;

  pc_src    <= pcs   and cond_ex;
  reg_write <= reg_w and cond_ex;
  mem_write <= mem_w and cond_ex and not reset;
end architecture;
