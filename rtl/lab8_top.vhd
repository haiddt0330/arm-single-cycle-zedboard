-- Lab 8: Datapath Probe
--   SW3..SW0 : chon thanh ghi Rn (R0..R15)
--   SW7..SW4 : hang so 4 bit (bit thap cua lenh, qua khoi Extend)
--   LD7..LD0 : 8 bit thap cua ALUResult = Rn + imm4
--   BTNC     : xung nhip tay, ghi Rn = Rn + imm4 va PC = PC + 4
--   BTNR     : reset PC (tap thanh ghi khong co reset)
library ieee;
use ieee.std_logic_1164.all;

entity lab8_top is
  generic (DEBOUNCE_CYCLES : positive := 1_000_000);
  port (
    clk        : in  std_logic;
    btnc, btnr : in  std_logic;
    sw         : in  std_logic_vector(7 downto 0);
    led        : out std_logic_vector(7 downto 0)
  );
end entity;

architecture structural of lab8_top is
  signal clk_step          : std_logic;
  signal instr, alu_result : std_logic_vector(31 downto 0);
begin
  u_step : entity work.step_clock generic map (DEBOUNCE_CYCLES)
    port map (clk_in => clk, btn => btnc, clk_step => clk_step);

  -- Cond = AL, Rn = Rd = SW3..0, imm12 = SW7..4
  instr <= x"E28" & sw(3 downto 0) & sw(3 downto 0) & x"00" & sw(7 downto 4);

  u_dp : entity work.datapath
    port map (clk => clk_step, reset => btnr,
              pc_src => '0', reg_write => '1', memto_reg => '0', alu_src => '1',
              reg_src => "00", imm_src => "00", alu_control => "00", alu_flags => open,
              instr => instr, read_data => (others => '0'), pc => open,
              alu_result => alu_result, write_data => open,
              dbg_ra => "0000", dbg_rd => open);

  led <= alu_result(7 downto 0);
end architecture;
