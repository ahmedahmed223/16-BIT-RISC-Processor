----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_memory - tb_memory_stimulus
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for program memory and data memory
--   program memory: reads words from both programs (big endian, word aligned)
--   data memory: sync write, async read on both ports, MemW = 0 does not write
--
-- Dependencies: prog_mem.vhd, data_mem.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.tb_pkg.all;

entity tb_memory is
--  Port ( );
end tb_memory;

architecture tb_memory_stimulus of tb_memory is

component prog_mem is
    Port ( Prog_Sel : in STD_LOGIC_VECTOR (2 downto 0);
           Address : in STD_LOGIC_VECTOR (7 downto 0);
           Instruction : out STD_LOGIC_VECTOR (15 downto 0));
end component;

component data_mem is
    Port ( clk : in STD_LOGIC;
           MemW : in STD_LOGIC;
           Address : in STD_LOGIC_VECTOR (7 downto 0);
           Write_Data : in STD_LOGIC_VECTOR (15 downto 0);
           Read_Data : out STD_LOGIC_VECTOR (15 downto 0);
           View_Address : in STD_LOGIC_VECTOR (7 downto 0);
           View_Data : out STD_LOGIC_VECTOR (15 downto 0));
end component;

constant T_CLK : time := 8 ns;

signal clk_s : STD_LOGIC := '0';
signal running : boolean := true;
signal PAddr_s : STD_LOGIC_VECTOR(7 downto 0) := x"00";
signal Instr1_s, Instr2_s : STD_LOGIC_VECTOR(15 downto 0);
signal MemW_s : STD_LOGIC := '0';
signal DAddr_s, View_Address_s : STD_LOGIC_VECTOR(7 downto 0) := x"00";
signal Write_Data_s, Read_Data_s, View_Data_s : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');

begin

PM1: prog_mem port map (
    Prog_Sel => "000",
    Address => PAddr_s,
    Instruction => Instr1_s);

PM2: prog_mem port map (
    Prog_Sel => "001",
    Address => PAddr_s,
    Instruction => Instr2_s);

DM: data_mem port map (
    clk => clk_s,
    MemW => MemW_s,
    Address => DAddr_s,
    Write_Data => Write_Data_s,
    Read_Data => Read_Data_s,
    View_Address => View_Address_s,
    View_Data => View_Data_s);

clk_s <= not clk_s after T_CLK / 2 when running else '0';

process
    variable errors : natural := 0;
begin
    -- program memory, async read
    PAddr_s <= x"00"; wait for 1 ns;
    check("P1 word at 00", Instr1_s, x"2045", errors);
    check("P2 word at 00", Instr2_s, x"2048", errors);
    PAddr_s <= x"14"; wait for 1 ns;
    check("P1 word at 14 (lw r4, 6(r0))", Instr1_s, x"4106", errors);
    PAddr_s <= x"1E"; wait for 1 ns;
    check("P2 word at 1E (jmp LOOP1)", Instr2_s, x"9FF7", errors);
    PAddr_s <= x"2A"; wait for 1 ns;
    check("P1 word at 2A (halt)", Instr1_s, x"F000", errors);
    PAddr_s <= x"2B"; wait for 1 ns;
    check("P1 odd address 2B reads the same word", Instr1_s, x"F000", errors);
    PAddr_s <= x"36"; wait for 1 ns;
    check("P2 word at 36 (halt)", Instr2_s, x"F000", errors);
    PAddr_s <= x"40"; wait for 1 ns;
    check("P1 empty space is 0", Instr1_s, x"0000", errors);

    -- data memory, write 0x1234 to address 4
    wait until falling_edge(clk_s);
    DAddr_s <= x"04";
    Write_Data_s <= x"1234";
    MemW_s <= '1';
    wait until falling_edge(clk_s);
    MemW_s <= '0';
    wait for 1 ns;
    check("read port mem[4]", Read_Data_s, x"1234", errors);
    check_mem(4, 16#1234#, View_Address_s, View_Data_s, errors);

    -- write address 6, address 4 must not change
    DAddr_s <= x"06";
    Write_Data_s <= x"ABCD";
    MemW_s <= '1';
    wait until falling_edge(clk_s);
    MemW_s <= '0';
    check_mem(6, 16#ABCD#, View_Address_s, View_Data_s, errors);
    check_mem(4, 16#1234#, View_Address_s, View_Data_s, errors);

    -- MemW = 0 does not write
    DAddr_s <= x"04";
    Write_Data_s <= x"FFFF";
    wait until falling_edge(clk_s);
    check_mem(4, 16#1234#, View_Address_s, View_Data_s, errors);

    final_report("tb_memory", errors);
    running <= false;
    wait;
end process;

end tb_memory_stimulus;
