-- PC Logic: PC bi ghi khi gap lenh B hoac lenh ghi vao R15
library ieee;
use ieee.std_logic_1164.all;

entity pc_logic is
  port (
    rd     : in  std_logic_vector(3 downto 0);
    branch : in  std_logic;
    reg_w  : in  std_logic;
    pcs    : out std_logic
  );
end entity;

architecture rtl of pc_logic is
begin
  pcs <= '1' when branch = '1' or (rd = "1111" and reg_w = '1') else '0';
end architecture;
