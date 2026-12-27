-- Thanh ghi bo dem chuong trinh, reset bat dong bo ve dia chi 0
library ieee;
use ieee.std_logic_1164.all;

entity pc_reg is
  port (
    clk, reset : in  std_logic;
    d          : in  std_logic_vector(31 downto 0);
    q          : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of pc_reg is
  signal r : std_logic_vector(31 downto 0) := (others => '0');
begin
  process (clk, reset)
  begin
    if reset = '1' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      r <= d;
    end if;
  end process;
  q <= r;
end architecture;
