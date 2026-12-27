-- Kiem tra 3 mach thu tren board (rut ngan thoi gian chong doi phim)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_lab_tops is
end entity;

architecture sim of tb_lab_tops is
  signal clk                       : std_logic := '0';
  signal done                      : boolean := false;
  signal sw8, led8, sw9, led9      : std_logic_vector(7 downto 0) := x"00";
  signal sw10, led10               : std_logic_vector(7 downto 0) := x"00";
  signal c8, r8, c9, r9, u9        : std_logic := '0';
  signal c10, u10                  : std_logic := '0';
begin
  clk <= not clk after 5 ns when not done else '0';

  l8 : entity work.lab8_top generic map (4)
    port map (clk => clk, btnc => c8, btnr => r8, sw => sw8, led => led8);
  l9 : entity work.lab9_top generic map (4)
    port map (clk => clk, btnc => c9, btnr => r9, btnu => u9, sw => sw9, led => led9);
  l10 : entity work.lab10_top generic map (4)
    port map (clk => clk, btnc => c10, btnu => u10, sw => sw10, led => led10);

  process
    procedure press(signal b : out std_logic) is
    begin
      b <= '1'; wait for 100 ns; b <= '0'; wait for 100 ns;
    end procedure;
  begin
    -- Lab 8: R2 += 5 hai lan
    r8 <= '1'; wait for 50 ns; r8 <= '0';
    sw8 <= x"52"; wait for 10 ns;
    assert led8 = x"05" report "Lab8 SAI 1" severity failure;
    press(c8); press(c8);
    sw8 <= x"02"; wait for 10 ns;
    assert led8 = x"0A" report "Lab8 SAI 2" severity failure;
    sw8 <= x"0F"; wait for 10 ns;  -- R15 = PC + 8 = 8 + 8
    assert led8 = x"10" report "Lab8 SAI R15" severity failure;

    -- Lab 9: LD0 RegWrite, LD1 MemWrite
    r9 <= '1'; wait for 50 ns; r9 <= '0';
    sw9 <= "000000" & "01"; wait for 10 ns;      -- STR
    assert led9(1) = '1' and led9(0) = '0' report "Lab9 STR SAI" severity failure;
    sw9 <= "000001" & "01"; wait for 10 ns;      -- LDR
    assert led9(1) = '0' and led9(0) = '1' and led9(3) = '1' report "Lab9 LDR SAI" severity failure;
    sw9 <= "000000" & "10"; wait for 10 ns;      -- B
    assert led9(4) = '1' report "Lab9 B SAI" severity failure;
    u9 <= '1'; sw9 <= "000000" & "01"; wait for 10 ns;
    assert led9(1) = '0' report "Lab9 EQ khi Z=0 SAI" severity failure;
    u9 <= '0'; sw9 <= "001001" & "00"; wait for 10 ns;  -- ADDS
    press(c9);                                          -- chot Z = 1
    u9 <= '1'; sw9 <= "000000" & "01"; wait for 10 ns;
    assert led9(1) = '1' report "Lab9 EQ khi Z=1 SAI" severity failure;

    -- Lab 10: chay tung lenh
    sw10 <= x"80"; wait for 50 ns; sw10 <= x"00"; wait for 10 ns;
    assert led10 = x"00" report "Lab10 reset SAI" severity failure;
    press(c10); press(c10); press(c10);
    assert led10 = x"0C" report "Lab10 PC SAI" severity failure;
    sw10 <= x"02"; u10 <= '1'; wait for 10 ns;
    assert led10 = x"05" report "Lab10 probe R2 SAI" severity failure;
    sw10 <= x"03"; wait for 10 ns;
    assert led10 = x"0C" report "Lab10 probe R3 SAI" severity failure;
    u10 <= '0';
    report "TB_LAB_TOPS: PASS";
    done <= true;
    wait;
  end process;
end architecture;
