-- Testbench chuc nang tu dong: so tung lan ghi DMEM voi kich ban ly thuyet
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_cpu is
end entity;

architecture sim of tb_cpu is
  constant T : time := 20 ns;  -- 50 MHz
  signal clk, reset    : std_logic := '1';
  signal done          : boolean := false;
  signal sw            : std_logic_vector(7 downto 0) := x"05";
  signal led           : std_logic_vector(7 downto 0);
  signal pc, instr, alu_result, write_data : std_logic_vector(31 downto 0);
  signal mem_write     : std_logic;

  type pair is array (0 to 1) of natural;  -- (dia chi, du lieu)
  type pair_array is array (natural range <>) of pair;
  constant EXPECTED : pair_array := (
    (16#40#, 16#16#), (16#44#, 16#02#), (16#48#, 16#08#), (16#4C#, 16#0E#),
    (16#50#, 16#55#),
    (16#00#,  5), (16#04#,  8), (16#08#, 11), (16#0C#, 14),
    (16#10#, 17), (16#14#, 20), (16#18#, 23), (16#1C#, 26),
    (16#54#, 16#7C#), (16#58#, 16#04#), (16#5C#, 16#A5#),
    (16#400#, 16#7C#));
begin
  clk <= not clk after T/2 when not done else '0';

  dut : entity work.arm_system
    port map (clk => clk, reset => reset, sw => sw, led => led,
              dbg_pc => pc, dbg_instr => instr, dbg_alu_result => alu_result,
              dbg_write_data => write_data, dbg_mem_write => mem_write);

  process
    variable k : natural := 0;
    variable n : natural := 0;
  begin
    wait for 4*T + T/4;
    reset <= '0';
    while k <= EXPECTED'high loop
      wait until falling_edge(clk);
      n := n + 1;
      assert n < 500 report "Qua thoi gian cho" severity failure;
      if mem_write = '1' then
        assert unsigned(alu_result) = EXPECTED(k)(0) and unsigned(write_data) = EXPECTED(k)(1)
          report "SAI o lan ghi " & integer'image(k) & ": dia chi "
                 & integer'image(to_integer(unsigned(alu_result))) & ", du lieu "
                 & integer'image(to_integer(unsigned(write_data)))
          severity failure;
        report "Ghi [" & integer'image(EXPECTED(k)(0)) & "] = "
               & integer'image(EXPECTED(k)(1)) & " dung";
        k := k + 1;
      end if;
    end loop;
    wait until falling_edge(clk);
    assert led = x"7C" report "LED sai" severity failure;
    report "TB_CPU: PASS, chu ky toi lan ghi LED dau tien = " & integer'image(n);
    done <= true;
    wait;
  end process;
end architecture;
