-- Dong bo 2 tang flip-flop cho tin hieu bat dong bo (nut nhan, cong tac)
library ieee;
use ieee.std_logic_1164.all;

entity sync2 is
  generic (WIDTH : positive := 1; INIT : std_logic := '0');
  port (
    clk : in  std_logic;
    d   : in  std_logic_vector(WIDTH-1 downto 0);
    q   : out std_logic_vector(WIDTH-1 downto 0)
  );
end entity;

architecture rtl of sync2 is
  signal s1, s2 : std_logic_vector(WIDTH-1 downto 0) := (others => INIT);
  attribute ASYNC_REG : string;
  attribute ASYNC_REG of s1, s2 : signal is "TRUE";
begin
  process (clk)
  begin
    if rising_edge(clk) then
      s1 <= d;
      s2 <= s1;
    end if;
  end process;
  q <= s2;
end architecture;
