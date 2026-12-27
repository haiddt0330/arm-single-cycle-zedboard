-- He thong: CPU + IMEM + DMEM + cong vao/ra anh xa bo nho
--   0x000 - 0x0FF : DMEM
--   0x400         : LED (ghi, 8 bit thap)
--   0x404         : cong tac SW (doc, 8 bit thap)
library ieee;
use ieee.std_logic_1164.all;
use work.prog_path_pkg.all;

entity arm_system is
  generic (FILE_NAME : string := PROG_FILE);
  port (
    clk, reset     : in  std_logic;
    sw             : in  std_logic_vector(7 downto 0);
    led            : out std_logic_vector(7 downto 0);
    -- quan sat khi mo phong
    dbg_pc         : out std_logic_vector(31 downto 0);
    dbg_instr      : out std_logic_vector(31 downto 0);
    dbg_alu_result : out std_logic_vector(31 downto 0);
    dbg_write_data : out std_logic_vector(31 downto 0);
    dbg_mem_write  : out std_logic;
    dbg_ra         : in  std_logic_vector(3 downto 0) := "0000";
    dbg_rd         : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of arm_system is
  signal pc, instr, alu_result, write_data : std_logic_vector(31 downto 0);
  signal read_data, ram_data, io_data      : std_logic_vector(31 downto 0);
  signal mem_write, io_sel, ram_we, led_we : std_logic;
  signal led_r                             : std_logic_vector(7 downto 0) := (others => '0');
begin
  u_cpu : entity work.arm
    port map (clk => clk, reset => reset, pc => pc, instr => instr,
              mem_write => mem_write, alu_result => alu_result,
              write_data => write_data, read_data => read_data,
              dbg_ra => dbg_ra, dbg_rd => dbg_rd);
  u_imem : entity work.imem generic map (FILE_NAME) port map (a => pc, rd => instr);
  u_dmem : entity work.dmem
    port map (clk => clk, we => ram_we, a => alu_result, wd => write_data, rd => ram_data);

  -- Giai ma dia chi
  io_sel  <= alu_result(10);
  ram_we  <= mem_write and not io_sel;
  led_we  <= mem_write and io_sel and not alu_result(2);
  io_data <= x"000000" & sw when alu_result(2) = '1' else x"000000" & led_r;
  u_rd_mux : entity work.mux2 generic map (32)
    port map (d0 => ram_data, d1 => io_data, sel => io_sel, y => read_data);

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        led_r <= (others => '0');
      elsif led_we = '1' then
        led_r <= write_data(7 downto 0);
      end if;
    end if;
  end process;

  led            <= led_r;
  dbg_pc         <= pc;
  dbg_instr      <= instr;
  dbg_alu_result <= alu_result;
  dbg_write_data <= write_data;
  dbg_mem_write  <= mem_write;
end architecture;
