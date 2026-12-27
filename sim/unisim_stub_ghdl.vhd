-- CHI dung khi mo phong bang GHDL. Vivado da co san thu vien UNISIM.
library ieee;
use ieee.std_logic_1164.all;
package vcomponents is
  component BUFG port (O : out std_ulogic; I : in std_ulogic); end component;
end package;
library ieee;
use ieee.std_logic_1164.all;
entity BUFG is port (O : out std_ulogic; I : in std_ulogic); end entity;
architecture sim of BUFG is begin O <= I; end architecture;
