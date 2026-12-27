-- Lab 9: bang chan tri Decoder, Condition Check va cap nhat co
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_controller is
end entity;

architecture sim of tb_controller is
  signal clk                  : std_logic := '0';
  signal reset                : std_logic := '1';
  signal instr                : std_logic_vector(31 downto 12) := x"E0000";
  signal alu_flags            : std_logic_vector(3 downto 0) := "0000";
  signal pcsrc, rw, mw, m2r, asrc : std_logic;
  signal reg_src, imm_src, ctl    : std_logic_vector(1 downto 0);
begin
  dut : entity work.controller
    port map (clk => clk, reset => reset, instr => instr, alu_flags => alu_flags,
              pc_src => pcsrc, reg_write => rw, mem_write => mw, memto_reg => m2r,
              alu_src => asrc, reg_src => reg_src, imm_src => imm_src, alu_control => ctl);

  process
    -- e = PCSrc RegWrite MemWrite MemtoReg ALUSrc ImmSrc RegSrc ALUControl
    procedure check(i : std_logic_vector(19 downto 0);
                    e : std_logic_vector(10 downto 0); name : string) is
    begin
      instr <= i; wait for 2 ns;
      assert (pcsrc & rw & mw & m2r & asrc & imm_src & reg_src & ctl) = e
        report "SAI: " & name severity failure;
    end procedure;
    procedure tick is
    begin
      wait for 2 ns; clk <= '1'; wait for 2 ns; clk <= '0'; wait for 1 ns;
    end procedure;
    -- phat lenh co S = 1 voi ALUFlags cho truoc
    procedure set_flags(cmd : std_logic_vector(3 downto 0);
                        f   : std_logic_vector(3 downto 0)) is
    begin
      instr <= x"E" & "00" & '0' & cmd & '1' & x"12"; alu_flags <= f; tick;
      instr <= x"E0000"; alu_flags <= "0000";
    end procedure;
    -- gia tri mong doi cua cac dieu kien
    function holds(c : natural; f : std_logic_vector(3 downto 0)) return boolean is
      constant n : boolean := f(3) = '1';
      constant z : boolean := f(2) = '1';
      constant cy : boolean := f(1) = '1';
      constant v : boolean := f(0) = '1';
    begin
      case c is
        when 0 => return z;            when 1 => return not z;
        when 2 => return cy;           when 3 => return not cy;
        when 4 => return n;            when 5 => return not n;
        when 6 => return v;            when 7 => return not v;
        when 8 => return cy and not z; when 9 => return not cy or z;
        when 10 => return n = v;       when 11 => return n /= v;
        when 12 => return not z and n = v;
        when 13 => return z or n /= v;
        when 14 => return true;
        when others => return false;
      end case;
    end function;
    variable f : std_logic_vector(3 downto 0);
  begin
    wait for 5 ns; reset <= '0';
    check(x"E0812", "01000000000", "ADD reg");
    check(x"E0412", "01000000001", "SUB reg");
    check(x"E0012", "01000000010", "AND reg");
    check(x"E1812", "01000000011", "ORR reg");
    check(x"E2812", "01001000000", "ADD imm");
    check(x"E5912", "01011010000", "LDR");
    check(x"E5812", "00101011000", "STR");
    check(x"EA000", "10001100100", "B");
    check(x"E281F", "11001000000", "ADD vao R15");

    for k in 0 to 15 loop
      f := std_logic_vector(to_unsigned(k, 4));
      set_flags("0100", f);  -- ADDS ghi ca NZCV
      for c in 0 to 15 loop
        instr <= std_logic_vector(to_unsigned(c, 4)) & x"5812"; wait for 1 ns;
        assert (mw = '1') = holds(c, f) report "Dieu kien SAI" severity failure;
      end loop;
    end loop;

    -- AND/ORR chi ghi N, Z; giu nguyen C, V
    set_flags("0100", "0011");
    set_flags("0000", "0100");
    instr <= x"25812"; wait for 1 ns; assert mw = '1' report "C bi mat" severity failure;
    instr <= x"05812"; wait for 1 ns; assert mw = '1' report "Z khong duoc ghi" severity failure;
    -- SUB ghi ca 4 co
    set_flags("0010", "0000");
    instr <= x"25812"; wait for 1 ns; assert mw = '0' report "SUBS khong ghi C" severity failure;
    -- dieu kien sai thi khong ghi co
    instr <= x"00512"; alu_flags <= "0100"; tick;  -- SUBSEQ khi Z = 0
    instr <= x"05812"; wait for 1 ns; assert mw = '0' report "Ghi co khi CondEx = 0" severity failure;
    report "TB_CONTROLLER: PASS";
    wait;
  end process;
end architecture;
