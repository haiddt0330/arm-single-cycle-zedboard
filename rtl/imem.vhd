-- Bo nho lenh 64 tu x 32 bit, doc to hop (distributed ROM).
-- Noi dung nap tu file hex: dung 64 dong, moi dong 8 chu so hex.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;
use std.textio.all;
use work.prog_path_pkg.all;

entity imem is
  generic (FILE_NAME : string := PROG_FILE);
  port (
    a  : in  std_logic_vector(31 downto 0);
    rd : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of imem is
  type rom_type is array (0 to 63) of std_logic_vector(31 downto 0);

  impure function load_program return rom_type is
    file f       : text open read_mode is FILE_NAME;
    variable l   : line;
    variable w   : std_logic_vector(31 downto 0);
    variable rom : rom_type;
  begin
    for i in rom_type'range loop
      readline(f, l);
      hread(l, w);
      rom(i) := w;
    end loop;
    return rom;
  end function;

  constant ROM : rom_type := load_program;
begin
  rd <= ROM(to_integer(unsigned(a(7 downto 2))));
end architecture;
