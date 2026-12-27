-- Decoder (Lab 9) = Main Decoder + ALU Decoder + PC Logic
library ieee;
use ieee.std_logic_1164.all;

entity decoder is
  port (
    op          : in  std_logic_vector(1 downto 0);
    funct       : in  std_logic_vector(5 downto 0);
    rd          : in  std_logic_vector(3 downto 0);
    flag_w      : out std_logic_vector(1 downto 0);
    pcs         : out std_logic;
    reg_w       : out std_logic;
    mem_w       : out std_logic;
    memto_reg   : out std_logic;
    alu_src     : out std_logic;
    imm_src     : out std_logic_vector(1 downto 0);
    reg_src     : out std_logic_vector(1 downto 0);
    alu_control : out std_logic_vector(1 downto 0)
  );
end entity;

architecture structural of decoder is
  signal branch, reg_w_main, reg_w_i, alu_op, cmd_valid : std_logic;
begin
  u_main : entity work.main_decoder
    port map (op => op, funct5 => funct(5), funct0 => funct(0),
              branch => branch, memto_reg => memto_reg, mem_w => mem_w,
              alu_src => alu_src, imm_src => imm_src, reg_w => reg_w_main,
              reg_src => reg_src, alu_op => alu_op);
  u_aludec : entity work.alu_decoder
    port map (alu_op => alu_op, cmd => funct(4 downto 1), s => funct(0),
              alu_control => alu_control, flag_w => flag_w, cmd_valid => cmd_valid);

  reg_w_i <= reg_w_main and cmd_valid;   -- lenh chua ho tro khong ghi thanh ghi
  reg_w   <= reg_w_i;

  u_pclogic : entity work.pc_logic
    port map (rd => rd, branch => branch, reg_w => reg_w_i, pcs => pcs);
end architecture;
