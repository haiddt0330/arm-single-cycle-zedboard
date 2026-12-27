-- Lab 8, Problem 2: dat tin hieu dieu khien bang tay, kiem tra ALUResult va PC'
library ieee;
use ieee.std_logic_1164.all;

entity tb_datapath is
end entity;

architecture sim of tb_datapath is
  signal clk                                : std_logic := '0';
  signal reset                              : std_logic := '1';
  signal pc_src, reg_write, memto_reg, asrc : std_logic := '0';
  signal reg_src, imm_src, ctl              : std_logic_vector(1 downto 0) := "00";
  signal flags                              : std_logic_vector(3 downto 0);
  signal instr, read_data                   : std_logic_vector(31 downto 0) := (others => '0');
  signal pc, alu_result, write_data         : std_logic_vector(31 downto 0);
begin
  dut : entity work.datapath
    port map (clk => clk, reset => reset, pc_src => pc_src, reg_write => reg_write,
              memto_reg => memto_reg, alu_src => asrc, reg_src => reg_src,
              imm_src => imm_src, alu_control => ctl, alu_flags => flags,
              instr => instr, read_data => read_data, pc => pc,
              alu_result => alu_result, write_data => write_data,
              dbg_ra => "0000", dbg_rd => open);

  process
    procedure tick is
    begin
      wait for 5 ns; clk <= '1'; wait for 5 ns; clk <= '0'; wait for 1 ns;
    end procedure;
  begin
    wait for 5 ns; reset <= '0'; wait for 1 ns;
    assert pc = x"00000000" report "PC sau reset SAI" severity failure;

    -- ADD R1, R15, #0  ->  R1 = PC + 8 = 8
    instr <= x"E28F1000"; reg_write <= '1'; asrc <= '1'; wait for 1 ns;
    assert alu_result = x"00000008" report "R15 SAI" severity failure;
    tick;
    assert pc = x"00000004" report "PC + 4 SAI" severity failure;

    -- ADD R0, R1, #5  ->  ALUResult = 13
    instr <= x"E2810005"; wait for 1 ns;
    assert alu_result = x"0000000D" report "ADD SAI" severity failure;
    tick;
    assert pc = x"00000008" report "PC' SAI" severity failure;

    -- LDR R2, [R0, #4]  ->  dia chi 17, R2 = ReadData
    instr <= x"E5902004"; imm_src <= "01"; memto_reg <= '1';
    read_data <= x"000000A5"; wait for 1 ns;
    assert alu_result = x"00000011" report "Dia chi LDR SAI" severity failure;
    tick;

    -- STR R2, [R0, #0]  ->  WriteData = R2
    instr <= x"E5802000"; reg_src <= "10"; reg_write <= '0'; memto_reg <= '0'; wait for 1 ns;
    assert write_data = x"000000A5" and alu_result = x"0000000D" report "STR SAI" severity failure;
    tick;
    assert pc = x"00000010" report "PC SAI" severity failure;

    -- B +3 lenh  ->  PC' = PC + 8 + 12 = 36
    instr <= x"EA000003"; reg_src <= "01"; imm_src <= "10"; pc_src <= '1'; wait for 1 ns;
    assert alu_result = x"00000024" report "Dich B SAI" severity failure;
    tick;
    assert pc = x"00000024" report "Nhay SAI" severity failure;
    report "TB_DATAPATH: PASS";
    wait;
  end process;
end architecture;
