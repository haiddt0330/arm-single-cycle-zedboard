-- Condition Check (Lab 9): truong Cond so voi co NZCV
library ieee;
use ieee.std_logic_1164.all;

entity condcheck is
  port (
    cond    : in  std_logic_vector(3 downto 0);
    flags   : in  std_logic_vector(3 downto 0);  -- N Z C V
    cond_ex : out std_logic
  );
end entity;

architecture rtl of condcheck is
  signal n, z, c, v : std_logic;
begin
  n <= flags(3);
  z <= flags(2);
  c <= flags(1);
  v <= flags(0);

  with cond select cond_ex <=
    z                      when "0000",  -- EQ
    not z                  when "0001",  -- NE
    c                      when "0010",  -- CS/HS
    not c                  when "0011",  -- CC/LO
    n                      when "0100",  -- MI
    not n                  when "0101",  -- PL
    v                      when "0110",  -- VS
    not v                  when "0111",  -- VC
    c and not z            when "1000",  -- HI
    (not c) or z           when "1001",  -- LS
    n xnor v               when "1010",  -- GE
    n xor v                when "1011",  -- LT
    (not z) and (n xnor v) when "1100",  -- GT
    z or (n xor v)         when "1101",  -- LE
    '1'                    when "1110",  -- AL
    '0'                    when others;
end architecture;
