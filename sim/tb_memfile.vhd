-- Lab 10: chay memfile.dat, thanh cong khi ghi 7 vao dia chi 100
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.prog_path_pkg.all;

entity tb_memfile is
end entity;

architecture sim of tb_memfile is
  signal clk       : std_logic := '0';
  signal reset     : std_logic := '1';
  signal done      : boolean := false;
  signal a, wd     : std_logic_vector(31 downto 0);
  signal mem_write : std_logic;
begin
  clk <= not clk after 10 ns when not done else '0';

  dut : entity work.arm_system
    generic map (MEM_FILE)
    port map (clk => clk, reset => reset, sw => x"00", led => open,
              dbg_pc => open, dbg_instr => open, dbg_alu_result => a,
              dbg_write_data => wd, dbg_mem_write => mem_write,
              dbg_ra => "0000", dbg_rd => open);

  process
  begin
    wait for 45 ns; reset <= '0';
    for i in 1 to 100 loop
      wait until falling_edge(clk);
      if mem_write = '1' then
        if unsigned(a) = 100 and unsigned(wd) = 7 then
          report "TB_MEMFILE: PASS (ghi 7 vao dia chi 100)";
          done <= true;
          wait;
        else
          assert unsigned(a) = 96 and unsigned(wd) = 7 report "Ghi SAI" severity failure;
        end if;
      end if;
    end loop;
    report "Khong thay ket qua" severity failure;
  end process;
end architecture;
