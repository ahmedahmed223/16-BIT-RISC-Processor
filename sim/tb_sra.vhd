----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 12/05/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_sra - sim
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: sra extension testbench (Member 4)
--   program memory is set to the sra test program (Prog_Sel = 101), PC starts at 0
--   runs until HALT, counts the clock cycles, then checks data memory
--   the test: sra keeps the sign: -8 >> 1 = -4 (0xFFFC), srl of the same value gives 0x7FFC,
--   a positive value works like srl (12 -> 6), and -1 stays -1 (0xFFFF)
--   expected memory (addresses 0, 2, 4, 6): 0xFFFC, 0x7FFC, 6, 0xFFFF
--   predicted cycles: 46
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

entity tb_sra is
--  Port ( );
end tb_sra;

architecture sim of tb_sra is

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
constant PREDICTED : natural := 46;

type int_arr is array(0 to 3) of natural;
constant Expected_Mem : int_arr := (65532, 32764, 6, 65535);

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
    Prog_Sel => "101",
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
    -- hold reset, release it right after a rising edge
    rst_s <= '1';
    wait for 3 * T_CLK;
    wait until rising_edge(clk_s);
    wait for 1 ns;
    rst_s <= '0';

    -- count clocks from reset release until halted goes high
    while Halted_s /= '1' loop
        wait until rising_edge(clk_s);
        wait for 1 ns;
        cycles := cycles + 1;
        cycles_s <= cycles;
        assert cycles < 2000 report "timeout, never reached HALT" severity failure;
    end loop;

    report "sra test halted at PC = 0x" & to_hex(PC_s) & " after " & integer'image(cycles) & " clock cycles";
    if cycles = PREDICTED then
        report "pass cycle count = predicted " & integer'image(PREDICTED);
    else
        report "FAIL cycle count " & integer'image(cycles) & ", predicted " & integer'image(PREDICTED) severity error;
        errors := errors + 1;
    end if;

    -- final data memory, one word every 2 bytes
    for i in 0 to 3 loop
        check_mem(2 * i, Expected_Mem(i), View_Address_s, View_Data_s, errors);
    end loop;

    final_report("tb_sra", errors);
    running <= false;
    wait;
end process;

end sim;
