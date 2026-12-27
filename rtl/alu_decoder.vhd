-- Bo giai ma ALU: tao ALUControl, FlagW va bao lenh khong ho tro
library ieee;
use ieee.std_logic_1164.all;

entity alu_decoder is
  port (
    alu_op      : in  std_logic;
    cmd         : in  std_logic_vector(3 downto 0);  -- Funct(4:1)
    s           : in  std_logic;                     -- Funct(0)
    alu_control : out std_logic_vector(1 downto 0);
    flag_w      : out std_logic_vector(1 downto 0);  -- (1): NZ, (0): CV
    cmd_valid   : out std_logic
  );
end entity;

architecture rtl of alu_decoder is
begin
  process (alu_op, cmd, s)
  begin
    alu_control <= "00";           -- LDR, STR, B: ALU cong dia chi
    flag_w      <= "00";
    cmd_valid   <= '1';
    if alu_op = '1' then
      case cmd is
        when "0100" => alu_control <= "00"; flag_w <= s & s;    -- ADD
        when "0010" => alu_control <= "01"; flag_w <= s & s;    -- SUB
        when "0000" => alu_control <= "10"; flag_w <= s & '0';  -- AND
        when "1100" => alu_control <= "11"; flag_w <= s & '0';  -- ORR
        when others => cmd_valid <= '0';
      end case;
    end if;
  end process;
end architecture;
