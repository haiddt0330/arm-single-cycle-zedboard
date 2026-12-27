-- Bo vi xu ly ARM don chu ky (Lab 10): ghep Controller va Datapath
library ieee;
use ieee.std_logic_1164.all;

entity arm is
  port (
    clk, reset : in  std_logic;
    pc         : out std_logic_vector(31 downto 0);
    instr      : in  std_logic_vector(31 downto 0);
    mem_write  : out std_logic;
    alu_result : out std_logic_vector(31 downto 0);
    write_data : out std_logic_vector(31 downto 0);
    read_data  : in  std_logic_vector(31 downto 0);
    dbg_ra     : in  std_logic_vector(3 downto 0) := "0000";
    dbg_rd     : out std_logic_vector(31 downto 0)
  );
end entity;

architecture structural of arm is
  signal pc_src, reg_write, memto_reg, alu_src : std_logic;
  signal reg_src, imm_src, alu_control         : std_logic_vector(1 downto 0);
  signal alu_flags                             : std_logic_vector(3 downto 0);
begin
  u_controller : entity work.controller
    port map (clk => clk, reset => reset, instr => instr(31 downto 12),
              alu_flags => alu_flags, pc_src => pc_src, reg_write => reg_write,
              mem_write => mem_write, memto_reg => memto_reg, alu_src => alu_src,
              reg_src => reg_src, imm_src => imm_src, alu_control => alu_control);
  u_datapath : entity work.datapath
    port map (clk => clk, reset => reset, pc_src => pc_src, reg_write => reg_write,
              memto_reg => memto_reg, alu_src => alu_src, reg_src => reg_src,
              imm_src => imm_src, alu_control => alu_control, alu_flags => alu_flags,
              instr => instr, read_data => read_data, pc => pc,
              alu_result => alu_result, write_data => write_data,
              dbg_ra => dbg_ra, dbg_rd => dbg_rd);
end architecture;
