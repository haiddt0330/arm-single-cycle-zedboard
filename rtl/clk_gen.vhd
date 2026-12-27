-- Chia doi xung nhip 100 MHz thanh 50 MHz cho CPU, dua qua BUFG
library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

entity clk_gen is
  port (
    clk_in  : in  std_logic;
    clk_cpu : out std_logic
  );
end entity;

architecture rtl of clk_gen is
  signal div : std_logic := '0';
begin
  process (clk_in)
  begin
    if rising_edge(clk_in) then
      div <= not div;
    end if;
  end process;
  u_bufg : BUFG port map (I => div, O => clk_cpu);
end architecture;
