-- Controller (Lab 9) = Decoder + Conditional Logic
library ieee;
use ieee.std_logic_1164.all;

entity controller is
  port (
    clk, reset  : in  std_logic;
    instr       : in  std_logic_vector(31 downto 12);
    alu_flags   : in  std_logic_vector(3 downto 0);
    pc_src      : out std_logic;
    reg_write   : out std_logic;
    mem_write   : out std_logic;
    memto_reg   : out std_logic;
    alu_src     : out std_logic;
    reg_src     : out std_logic_vector(1 downto 0);
    imm_src     : out std_logic_vector(1 downto 0);
    alu_control : out std_logic_vector(1 downto 0)
  );
end entity;

architecture structural of controller is
  signal flag_w            : std_logic_vector(1 downto 0);
  signal pcs, reg_w, mem_w : std_logic;
begin
  u_decoder : entity work.decoder
    port map (op => instr(27 downto 26), funct => instr(25 downto 20),
              rd => instr(15 downto 12), flag_w => flag_w, pcs => pcs,
              reg_w => reg_w, mem_w => mem_w, memto_reg => memto_reg,
              alu_src => alu_src, imm_src => imm_src, reg_src => reg_src,
              alu_control => alu_control);
  u_condlogic : entity work.condlogic
    port map (clk => clk, reset => reset, cond => instr(31 downto 28),
              alu_flags => alu_flags, flag_w => flag_w, pcs => pcs,
              reg_w => reg_w, mem_w => mem_w, pc_src => pc_src,
              reg_write => reg_write, mem_write => mem_write);
end architecture;
