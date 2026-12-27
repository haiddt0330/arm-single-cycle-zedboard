-- Chong doi phim: dong bo 2 tang, chi doi ngo ra khi phim on dinh du lau
-- (mac dinh 1_000_000 chu ky 100 MHz = 10 ms)
library ieee;
use ieee.std_logic_1164.all;

entity debounce is
  generic (CYCLES : positive := 1_000_000);
  port (
    clk : in  std_logic;
    d   : in  std_logic;
    q   : out std_logic
  );
end entity;

architecture rtl of debounce is
  signal s1, s2, q_r : std_logic := '0';
  signal cnt         : natural range 0 to CYCLES-1 := 0;
  attribute ASYNC_REG : string;
  attribute ASYNC_REG of s1, s2 : signal is "TRUE";
begin
  process (clk)
  begin
    if rising_edge(clk) then
      s1 <= d;
      s2 <= s1;
      if s2 = q_r then
        cnt <= 0;
      elsif cnt = CYCLES-1 then
        q_r <= s2;
        cnt <= 0;
      else
        cnt <= cnt + 1;
      end if;
    end if;
  end process;
  q <= q_r;
end architecture;
