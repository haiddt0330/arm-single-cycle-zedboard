-- Bo nho du lieu 64 tu x 32 bit: ghi dong bo, doc to hop (distributed RAM).
-- CPU don chu ky can doc xong trong cung chu ky nen khong dung BRAM.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dmem is
  port (
    clk, we : in  std_logic;
    a, wd   : in  std_logic_vector(31 downto 0);
    rd      : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of dmem is
  type ram_type is array (0 to 63) of std_logic_vector(31 downto 0);
  signal ram : ram_type := (others => (others => '0'));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        ram(to_integer(unsigned(a(7 downto 2)))) <= wd;
      end if;
    end if;
  end process;
  rd <= ram(to_integer(unsigned(a(7 downto 2))));
end architecture;
