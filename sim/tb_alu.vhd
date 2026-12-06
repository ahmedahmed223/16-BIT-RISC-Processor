----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_alu - tb_alu_stimulus
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for the ALU, every operation
--   plus a carry out case (2), an overflow case (3, 6) and a borrow case (7)
--
-- Dependencies: alu.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.tb_pkg.all;

entity tb_alu is
--  Port ( );
end tb_alu;

architecture tb_alu_stimulus of tb_alu is

component alu is
    Port ( A : in STD_LOGIC_VECTOR (15 downto 0);
           B : in STD_LOGIC_VECTOR (15 downto 0);
           OP : in STD_LOGIC_VECTOR (3 downto 0);
           Result : out STD_LOGIC_VECTOR (15 downto 0);
           Zero : out STD_LOGIC;
           Carry : out STD_LOGIC;
           Overflow : out STD_LOGIC);
end component;

-- cases 17 to 18 are xor (Member 1), 19 to 21 are sra (Member 4)
constant N : integer := 21;
type word_arr is array(1 to N) of STD_LOGIC_VECTOR(15 downto 0);
type nib_arr is array(1 to N) of STD_LOGIC_VECTOR(3 downto 0);

constant A_Array : word_arr := (x"0005", x"FFFF", x"7FFF", x"000C", x"0005", x"8000", x"0003", x"000D",
                                x"0005", x"0003", x"FFFA", x"0003", x"0005", x"8001", x"000C", x"8000",
                                x"000C", x"1234", x"FFF8", x"000C", x"8000");
constant B_Array : word_arr := (x"000C", x"0001", x"0001", x"0005", x"0005", x"0001", x"0005", x"0007",
                                x"000C", x"000D", x"0003", x"FFFA", x"0000", x"0000", x"0000", x"0000",
                                x"000A", x"1234", x"0000", x"0000", x"0000");
constant OP_Array : nib_arr := ("0000", "0000", "0000", "0001", "0001", "0001", "0001", "0010",
                                "0011", "0100", "0100", "0100", "0110", "0110", "0111", "0111",
                                "0101", "0101", "1000", "1000", "1000");
constant Result_Array : word_arr := (x"0011", x"0000", x"8000", x"0007", x"0000", x"7FFF", x"FFFE", x"0005",
                                     x"000D", x"0001", x"0001", x"0000", x"000A", x"0002", x"0006", x"4000",
                                     x"0006", x"0000", x"FFFC", x"0006", x"C000");
-- flags packed as "0" & Zero & Carry & Overflow
constant Flag_Array : nib_arr := ("0000", "0110", "0001", "0000", "0100", "0001", "0010", "0000",
                                  "0000", "0000", "0000", "0100", "0000", "0000", "0000", "0000",
                                  "0000", "0100", "0000", "0000", "0000");

signal A_s, B_s, Result_s : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
signal OP_s : STD_LOGIC_VECTOR(3 downto 0) := "0000";
signal Zero_s, Carry_s, Overflow_s : STD_LOGIC;

begin

UUT: alu port map (
    A => A_s,
    B => B_s,
    OP => OP_s,
    Result => Result_s,
    Zero => Zero_s,
    Carry => Carry_s,
    Overflow => Overflow_s);

process
    variable errors : natural := 0;
begin
    for i in 1 to N loop
        A_s  <= A_Array(i);
        B_s  <= B_Array(i);
        OP_s <= OP_Array(i);
        wait for 10 ns;
        check("case " & integer'image(i) & " result", Result_s, Result_Array(i), errors);
        check("case " & integer'image(i) & " flags 0ZCV", '0' & Zero_s & Carry_s & Overflow_s, Flag_Array(i), errors);
    end loop;
    final_report("tb_alu", errors);
    wait;
end process;

end tb_alu_stimulus;
