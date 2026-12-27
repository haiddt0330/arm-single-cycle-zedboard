-- Muc dinh cho ZedBoard: CLK = Y9, Reset = BTNC, SW0-7, LD0-7
library ieee;
use ieee.std_logic_1164.all;

entity zed_top is
  port (
    clk  : in  std_logic;
    btnc : in  std_logic;
    sw   : in  std_logic_vector(7 downto 0);
    led  : out std_logic_vector(7 downto 0)
  );
end entity;

architecture structural of zed_top is
  signal clk_cpu       : std_logic;
  signal btn_v, rst_v  : std_logic_vector(0 downto 0);
  signal sw_s          : std_logic_vector(7 downto 0);
begin
  btn_v(0) <= btnc;
  u_clk : entity work.clk_gen port map (clk_in => clk, clk_cpu => clk_cpu);
  u_sync_rst : entity work.sync2 generic map (1, '1')
    port map (clk => clk_cpu, d => btn_v, q => rst_v);
  u_sync_sw : entity work.sync2 generic map (8, '0')
    port map (clk => clk_cpu, d => sw, q => sw_s);
  u_sys : entity work.arm_system
    port map (clk => clk_cpu, reset => rst_v(0), sw => sw_s, led => led,
              dbg_pc => open, dbg_instr => open, dbg_alu_result => open,
              dbg_write_data => open, dbg_mem_write => open,
              dbg_ra => "0000", dbg_rd => open);
end architecture;
