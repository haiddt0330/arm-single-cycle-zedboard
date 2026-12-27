-- Duong du lieu cua bo vi xu ly don chu ky
library ieee;
use ieee.std_logic_1164.all;

entity datapath is
  port (
    clk, reset  : in  std_logic;
    -- tin hieu tu Control Unit
    pc_src      : in  std_logic;
    reg_write   : in  std_logic;
    memto_reg   : in  std_logic;
    alu_src     : in  std_logic;
    reg_src     : in  std_logic_vector(1 downto 0);
    imm_src     : in  std_logic_vector(1 downto 0);
    alu_control : in  std_logic_vector(1 downto 0);
    alu_flags   : out std_logic_vector(3 downto 0);
    -- giao tiep bo nho
    instr       : in  std_logic_vector(31 downto 0);
    read_data   : in  std_logic_vector(31 downto 0);
    pc          : out std_logic_vector(31 downto 0);
    alu_result  : out std_logic_vector(31 downto 0);
    write_data  : out std_logic_vector(31 downto 0);
    -- quan sat thanh ghi (dung cho probe tren board)
    dbg_ra      : in  std_logic_vector(3 downto 0) := "0000";
    dbg_rd      : out std_logic_vector(31 downto 0)
  );
end entity;

architecture structural of datapath is
  constant FOUR : std_logic_vector(31 downto 0) := x"00000004";
  signal pc_i, pc_next, pc_plus4, pc_plus8 : std_logic_vector(31 downto 0);
  signal ra1, ra2                          : std_logic_vector(3 downto 0);
  signal src_a, src_b, rd2, ext_imm        : std_logic_vector(31 downto 0);
  signal alu_res, result                   : std_logic_vector(31 downto 0);
begin
  -- Tinh PC ke tiep
  u_pc_mux : entity work.mux2 generic map (32)
    port map (d0 => pc_plus4, d1 => result, sel => pc_src, y => pc_next);
  u_pc : entity work.pc_reg
    port map (clk => clk, reset => reset, d => pc_next, q => pc_i);
  u_plus4 : entity work.adder port map (a => pc_i,     b => FOUR, y => pc_plus4);
  u_plus8 : entity work.adder port map (a => pc_plus4, b => FOUR, y => pc_plus8);

  -- Tap thanh ghi: B doc R15 lam Rn, STR doc Rd o cong thu hai
  u_ra1_mux : entity work.mux2 generic map (4)
    port map (d0 => instr(19 downto 16), d1 => "1111", sel => reg_src(0), y => ra1);
  u_ra2_mux : entity work.mux2 generic map (4)
    port map (d0 => instr(3 downto 0), d1 => instr(15 downto 12), sel => reg_src(1), y => ra2);
  u_rf : entity work.regfile
    port map (clk => clk, we3 => reg_write, ra1 => ra1, ra2 => ra2,
              wa3 => instr(15 downto 12), wd3 => result, r15 => pc_plus8,
              rd1 => src_a, rd2 => rd2, dbg_ra => dbg_ra, dbg_rd => dbg_rd);
  u_ext : entity work.extend
    port map (instr => instr(23 downto 0), imm_src => imm_src, ext_imm => ext_imm);

  -- ALU va ghi ket qua
  u_srcb_mux : entity work.mux2 generic map (32)
    port map (d0 => rd2, d1 => ext_imm, sel => alu_src, y => src_b);
  u_alu : entity work.alu
    port map (a => src_a, b => src_b, alu_control => alu_control,
              result => alu_res, alu_flags => alu_flags);
  u_res_mux : entity work.mux2 generic map (32)
    port map (d0 => alu_res, d1 => read_data, sel => memto_reg, y => result);

  pc         <= pc_i;
  alu_result <= alu_res;
  write_data <= rd2;
end architecture;
