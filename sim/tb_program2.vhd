----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: ahmed ahmed
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_program2 - sim
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: Program 2 testbench (loops, branches, comparisons)
--   program memory is set to Program 2 (Prog_Sel = 001), PC starts at 0
--   runs until HALT, counts the clock cycles, then checks data memory
--   expected: 8 at address 0, Fib = 0 1 1 2 3 5 8 13 at 2..16, 143 at 18
--   predicted cycles: 359
--
-- Dependencies: cpu_top.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.tb_pkg.all;

entity tb_program2 is
--  Port ( );
end tb_program2;

architecture sim of tb_program2 is

component cpu_top is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           Prog_Sel : in STD_LOGIC_VECTOR (2 downto 0);
           View_Address : in STD_LOGIC_VECTOR (7 downto 0);
           View_Data : out STD_LOGIC_VECTOR (15 downto 0);
           Halted : out STD_LOGIC;
           PC_Out : out STD_LOGIC_VECTOR (7 downto 0);
           Instr_Out : out STD_LOGIC_VECTOR (15 downto 0);
           State_Out : out STD_LOGIC_VECTOR (2 downto 0));
end component;

constant T_CLK : time := 8 ns;
constant PREDICTED : natural := 359;

type int_arr is array(0 to 9) of natural;
-- range, Fib[0..7], result
constant Expected_Mem : int_arr := (8, 0, 1, 1, 2, 3, 5, 8, 13, 143);

signal clk_s : STD_LOGIC := '0';
signal running : boolean := true;
signal rst_s : STD_LOGIC := '1';
signal View_Address_s : STD_LOGIC_VECTOR(7 downto 0) := x"00";
signal View_Data_s : STD_LOGIC_VECTOR(15 downto 0);
signal Halted_s : STD_LOGIC;
signal PC_s : STD_LOGIC_VECTOR(7 downto 0);
signal Instr_s : STD_LOGIC_VECTOR(15 downto 0);
signal State_s : STD_LOGIC_VECTOR(2 downto 0);
signal cycles_s : natural := 0;

begin

UUT: cpu_top port map (
    clk => clk_s,
    rst => rst_s,
    Prog_Sel => "001",
    View_Address => View_Address_s,
    View_Data => View_Data_s,
    Halted => Halted_s,
    PC_Out => PC_s,
    Instr_Out => Instr_s,
    State_Out => State_s);

clk_s <= not clk_s after T_CLK / 2 when running else '0';

process
    variable errors : natural := 0;
    variable cycles : natural := 0;
begin
    rst_s <= '1';
    wait for 3 * T_CLK;
    wait until rising_edge(clk_s);
    wait for 1 ns;
    rst_s <= '0';

    while Halted_s /= '1' loop
        wait until rising_edge(clk_s);
        wait for 1 ns;
        cycles := cycles + 1;
        cycles_s <= cycles;
        assert cycles < 5000 report "timeout, never reached HALT" severity failure;
    end loop;

    report "Program 2 halted at PC = 0x" & to_hex(PC_s) & " after " & integer'image(cycles) & " clock cycles";
    if cycles = PREDICTED then
        report "pass cycle count = predicted " & integer'image(PREDICTED);
    else
        report "FAIL cycle count " & integer'image(cycles) & ", predicted " & integer'image(PREDICTED) severity error;
        errors := errors + 1;
    end if;

    for i in 0 to 9 loop
        check_mem(2 * i, Expected_Mem(i), View_Address_s, View_Data_s, errors);
    end loop;

    final_report("Program 2", errors);
    running <= false;
    wait;
end process;

end sim;
