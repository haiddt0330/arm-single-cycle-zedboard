-- Testbench ALU: kiem tra ket qua va 4 co NZCV o cac truong hop bien
library ieee;
use ieee.std_logic_1164.all;

entity tb_alu is
end entity;

architecture sim of tb_alu is
  signal a, b, y : std_logic_vector(31 downto 0) := (others => '0');
  signal ctl     : std_logic_vector(1 downto 0)  := "00";
  signal flags   : std_logic_vector(3 downto 0);
begin
  dut : entity work.alu
    port map (a => a, b => b, alu_control => ctl, result => y, alu_flags => flags);

  process
    procedure check(ia, ib : std_logic_vector(31 downto 0);
                    ic     : std_logic_vector(1 downto 0);
                    ey     : std_logic_vector(31 downto 0);
                    ef     : std_logic_vector(3 downto 0)) is
    begin
      a <= ia; b <= ib; ctl <= ic;
      wait for 10 ns;
      assert y = ey and flags = ef report "ALU SAI" severity failure;
    end procedure;
  begin
    check(x"00000001", x"00000002", "00", x"00000003", "0000");
    check(x"FFFFFFFF", x"00000001", "00", x"00000000", "0110");  -- co nho
    check(x"7FFFFFFF", x"00000001", "00", x"80000000", "1001");  -- tran
    check(x"80000000", x"80000000", "00", x"00000000", "0111");
    check(x"00000005", x"00000005", "01", x"00000000", "0110");
    check(x"00000003", x"00000005", "01", x"FFFFFFFE", "1000");  -- co muon
    check(x"80000000", x"00000001", "01", x"7FFFFFFF", "0011");  -- tran
    check(x"F0F0F0F0", x"FF00FF00", "10", x"F000F000", "1000");
    check(x"0000FFFF", x"FFFF0000", "10", x"00000000", "0100");
    check(x"0F0F0000", x"00000F0F", "11", x"0F0F0F0F", "0000");
    report "TB_ALU: PASS";
    wait;
  end process;
end architecture;
