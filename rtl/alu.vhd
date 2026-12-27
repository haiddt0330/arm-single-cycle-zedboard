-- ALU 32 bit. ALUControl: 00 ADD, 01 SUB, 10 AND, 11 ORR
-- ALUFlags = N Z C V. ADD va SUB dung chung mot bo cong (SUB = A + not B + 1).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
  port (
    a, b        : in  std_logic_vector(31 downto 0);
    alu_control : in  std_logic_vector(1 downto 0);
    result      : out std_logic_vector(31 downto 0);
    alu_flags   : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of alu is
  signal b_sel      : std_logic_vector(31 downto 0);
  signal cin        : unsigned(0 downto 0);
  signal sum        : unsigned(32 downto 0);
  signal res        : std_logic_vector(31 downto 0);
  signal n, z, c, v : std_logic;
begin
  b_sel  <= not b when alu_control(0) = '1' else b;
  cin(0) <= alu_control(0);
  sum    <= ('0' & unsigned(a)) + ('0' & unsigned(b_sel)) + cin;

  with alu_control select res <=
    a and b                            when "10",
    a or b                             when "11",
    std_logic_vector(sum(31 downto 0)) when others;

  n <= res(31);
  z <= '1' when unsigned(res) = 0 else '0';
  c <= sum(32) and not alu_control(1);
  v <= (a(31) xnor b_sel(31)) and (a(31) xor sum(31)) and not alu_control(1);

  result    <= res;
  alu_flags <= n & z & c & v;
end architecture;
