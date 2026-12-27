-- Khoi mo rong hang so tuc thi
--   ImmSrc = 00 : imm8  mo rong khong dau        (xu ly du lieu)
--   ImmSrc = 01 : imm12 mo rong khong dau        (LDR/STR)
--   ImmSrc = 10 : imm24 mo rong co dau, nhan 4   (B)
library ieee;
use ieee.std_logic_1164.all;

entity extend is
  port (
    instr   : in  std_logic_vector(23 downto 0);
    imm_src : in  std_logic_vector(1 downto 0);
    ext_imm : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of extend is
  signal sign : std_logic_vector(5 downto 0);
begin
  sign <= (others => instr(23));
  with imm_src select ext_imm <=
    x"000000" & instr(7 downto 0)    when "00",
    x"00000"  & instr(11 downto 0)   when "01",
    sign & instr(23 downto 0) & "00" when others;
end architecture;
