-- Lab 10: CPU chay tung lenh tren board, nap memfile.dat
--   SW7      : reset
--   BTNC     : xung nhip tay (moi lan nhan chay 1 lenh)
--   LD7..LD0 : 8 bit thap cua PC
--   BTNU     : giu de xem 8 bit thap cua thanh ghi R0..R7 chon bang SW2..SW0
library ieee;
use ieee.std_logic_1164.all;
use work.prog_path_pkg.all;

entity lab10_top is
  generic (DEBOUNCE_CYCLES : positive := 1_000_000);
  port (
    clk        : in  std_logic;
    btnc, btnu : in  std_logic;
    sw         : in  std_logic_vector(7 downto 0);
    led        : out std_logic_vector(7 downto 0)
  );
end entity;

architecture structural of lab10_top is
  signal clk_step   : std_logic;
  signal pc, reg_q  : std_logic_vector(31 downto 0);
  signal probe_addr : std_logic_vector(3 downto 0);
begin
  u_step : entity work.step_clock generic map (DEBOUNCE_CYCLES)
    port map (clk_in => clk, btn => btnc, clk_step => clk_step);

  probe_addr <= '0' & sw(2 downto 0);

  u_sys : entity work.arm_system generic map (MEM_FILE)
    port map (clk => clk_step, reset => sw(7), sw => sw, led => open,
              dbg_pc => pc, dbg_instr => open, dbg_alu_result => open,
              dbg_write_data => open, dbg_mem_write => open,
              dbg_ra => probe_addr, dbg_rd => reg_q);

  led <= reg_q(7 downto 0) when btnu = '1' else pc(7 downto 0);
end architecture;
