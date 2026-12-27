-- Testbench muc board, chi dung chan vao/ra nen chay duoc ca
-- Behavioral lan Post-Implementation Timing Simulation.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_zed_top is
end entity;

architecture sim of tb_zed_top is
  signal clk, btnc : std_logic := '0';
  signal done      : boolean := false;
  signal sw, led   : std_logic_vector(7 downto 0) := (others => '0');
  type byte_array is array (0 to 7) of std_logic_vector(7 downto 0);
  -- Khai bao component: netlist Post-Implementation cua Vivado la Verilog
  component zed_top
    port (
      clk  : in  std_logic;
      btnc : in  std_logic;
      sw   : in  std_logic_vector(7 downto 0);
      led  : out std_logic_vector(7 downto 0)
    );
  end component;

  constant RESULTS : byte_array := (x"16", x"02", x"08", x"0E", x"55", x"7C", x"04", x"A5");
begin
  clk <= not clk after 5 ns when not done else '0';  -- 100 MHz

  dut : zed_top port map (clk => clk, btnc => btnc, sw => sw, led => led);

  process
  begin
    btnc <= '1';
    wait for 503 ns;             -- cho qua 100 ns GSR cua netlist Xilinx
    btnc <= '0';
    wait for 4 us;               -- chuong trinh chay xong phan tinh toan
    for i in 0 to 7 loop
      sw <= std_logic_vector(to_unsigned(i, 8));
      wait for 1 us;
      assert led = RESULTS(i)
        report "LED SAI voi SW = " & integer'image(i) severity failure;
      report "SW = " & integer'image(i) & " -> LED = "
             & integer'image(to_integer(unsigned(led))) & " dung";
    end loop;
    btnc <= '1';                 -- reset lai khi dang chay
    wait for 200 ns;
    assert led = x"00" report "Reset khong xoa LED" severity failure;
    btnc <= '0';
    wait for 5 us;
    assert led = x"A5" report "Sai sau khi reset lai" severity failure;
    report "TB_ZED_TOP: PASS";
    done <= true;
    wait;
  end process;
end architecture;
