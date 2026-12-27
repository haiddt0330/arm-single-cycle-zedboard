-- Bo giai ma chinh: giai ma Op = Instr(27:26) va Funct = Instr(25:20)
library ieee;
use ieee.std_logic_1164.all;

entity main_decoder is
  port (
    op        : in  std_logic_vector(1 downto 0);
    funct5    : in  std_logic;  -- bit I
    funct0    : in  std_logic;  -- bit S (xu ly du lieu) / bit L (bo nho)
    branch    : out std_logic;
    memto_reg : out std_logic;
    mem_w     : out std_logic;
    alu_src   : out std_logic;
    imm_src   : out std_logic_vector(1 downto 0);
    reg_w     : out std_logic;
    reg_src   : out std_logic_vector(1 downto 0);
    alu_op    : out std_logic
  );
end entity;

architecture rtl of main_decoder is
begin
  process (op, funct5, funct0)
  begin
    branch    <= '0';
    memto_reg <= '0';
    mem_w     <= '0';
    alu_src   <= '0';
    imm_src   <= "00";
    reg_w     <= '0';
    reg_src   <= "00";
    alu_op    <= '0';
    case op is
      when "00" =>                 -- ADD, SUB, AND, ORR
        reg_w   <= '1';
        alu_op  <= '1';
        alu_src <= funct5;
      when "01" =>                 -- LDR, STR
        alu_src <= '1';
        imm_src <= "01";
        if funct0 = '1' then
          reg_w     <= '1';
          memto_reg <= '1';
        else
          mem_w   <= '1';
          reg_src <= "10";
        end if;
      when "10" =>                 -- B
        branch  <= '1';
        alu_src <= '1';
        imm_src <= "10";
        reg_src <= "01";
      when others =>               -- khong ho tro: khong thay doi trang thai
        null;
    end case;
  end process;
end architecture;
