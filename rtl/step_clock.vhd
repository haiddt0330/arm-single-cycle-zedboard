-- Xung nhip tay: moi lan nhan nut tao dung mot suon len
library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

entity step_clock is
  generic (CYCLES : positive := 1_000_000);
  port (
    clk_in   : in  std_logic;
    btn      : in  std_logic;
    clk_step : out std_logic
  );
end entity;

architecture structural of step_clock is
  signal clean : std_logic;
begin
  u_db : entity work.debounce generic map (CYCLES) port map (clk => clk_in, d => btn, q => clean);
  u_bufg : BUFG port map (I => clean, O => clk_step);
end architecture;
