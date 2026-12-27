-- Bo cong 32 bit, dung cho PCPlus4 va PCPlus8
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder is
  port (
    a, b : in  std_logic_vector(31 downto 0);
    y    : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of adder is
begin
  y <= std_logic_vector(unsigned(a) + unsigned(b));
end architecture;
