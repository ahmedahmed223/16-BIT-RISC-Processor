----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_pc_unit - tb_pc_unit_stimulus
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for the PC unit
--   every PCSelect value: 01 PC + 2, 11 hold, 10 branch (forward and back),
--   00 jump backward
--
-- Dependencies: pc_unit.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.tb_pkg.all;

entity tb_pc_unit is
--  Port ( );
end tb_pc_unit;

architecture tb_pc_unit_stimulus of tb_pc_unit is

component pc_unit is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           PCSelect : in STD_LOGIC_VECTOR (1 downto 0);
           Imm_Ext : in STD_LOGIC_VECTOR (15 downto 0);
           Offset : in STD_LOGIC_VECTOR (11 downto 0);
           PC : out STD_LOGIC_VECTOR (7 downto 0));
end component;

constant T_CLK : time := 8 ns;

signal clk_s : STD_LOGIC := '0';
signal running : boolean := true;
signal rst_s : STD_LOGIC := '0';
signal PCSelect_s : STD_LOGIC_VECTOR(1 downto 0) := "11";
signal Imm_Ext_s : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
signal Offset_s : STD_LOGIC_VECTOR(11 downto 0) := (others => '0');
signal PC_s : STD_LOGIC_VECTOR(7 downto 0);

begin

UUT: pc_unit port map (
    clk => clk_s,
    rst => rst_s,
    PCSelect => PCSelect_s,
    Imm_Ext => Imm_Ext_s,
    Offset => Offset_s,
    PC => PC_s);

clk_s <= not clk_s after T_CLK / 2 when running else '0';

process
    variable errors : natural := 0;

    -- set the select on the falling edge, check after the next rising edge
    procedure step(sel : STD_LOGIC_VECTOR(1 downto 0); name : string; expected : STD_LOGIC_VECTOR(7 downto 0)) is
    begin
        wait until falling_edge(clk_s);
        PCSelect_s <= sel;
        wait until rising_edge(clk_s);
        wait for 1 ns;
        check(name, PC_s, expected, errors);
    end procedure;

begin
    rst_s <= '1';
    wait for 1 ns;
    check("reset PC", PC_s, x"00", errors);
    wait for T_CLK;
    rst_s <= '0';

    step("01", "PC + 2", x"02");
    step("01", "PC + 2 again", x"04");
    step("11", "11 holds the PC", x"04");

    Imm_Ext_s <= x"0003";   -- branch forward 3 instructions
    step("10", "branch +3 (04 + 6)", x"0A");

    Imm_Ext_s <= x"FFFE";   -- branch back 2 instructions
    step("10", "branch -2 (0A - 4)", x"06");

    Offset_s <= x"FFD";     -- jump back 3 instructions
    step("00", "jump -3 (06 - 6)", x"00");

    final_report("tb_pc_unit", errors);
    running <= false;
    wait;
end process;

end tb_pc_unit_stimulus;
