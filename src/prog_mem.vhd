----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: prog_mem - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: program memory, 256 x 8 (byte addressable, 8 bit address)
--   a 16 bit instruction is 2 bytes, high byte at the even address (big endian)
--   async read, so the instruction shows up in the same clock as the address
--   Prog_Sel picks the program: 0 = Program 1, 1 = Program 2
--   (a button on the zybo, so both programs run without a new bitstream)
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: machine code is the same as the Week 1 report
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity prog_mem is
    Port ( Prog_Sel : in STD_LOGIC;
           Address : in STD_LOGIC_VECTOR (7 downto 0);
           Instruction : out STD_LOGIC_VECTOR (15 downto 0));
end prog_mem;

architecture Behavioral of prog_mem is

type rom_type is array (0 to 255) of STD_LOGIC_VECTOR(7 downto 0);

-- Program 1: data and ALU operations
constant PROGRAM_1 : rom_type := (
    x"20", x"45",   -- 00: addi r1, r0, 5     ; A = 5
    x"50", x"40",   -- 02: sw   r1, 0(r0)
    x"20", x"8C",   -- 04: addi r2, r0, 12    ; B = 12
    x"50", x"82",   -- 06: sw   r2, 2(r0)
    x"02", x"98",   -- 08: add  r3, r1, r2    ; 17
    x"50", x"C4",   -- 0A: sw   r3, 4(r0)
    x"02", x"9B",   -- 0C: or   r3, r1, r2    ; 13
    x"50", x"C6",   -- 0E: sw   r3, 6(r0)
    x"02", x"9A",   -- 10: and  r3, r1, r2    ; 4
    x"50", x"C8",   -- 12: sw   r3, 8(r0)
    x"41", x"06",   -- 14: lw   r4, 6(r0)     ; reload arr[1]
    x"41", x"48",   -- 16: lw   r5, 8(r0)     ; reload arr[2]
    x"09", x"59",   -- 18: sub  r3, r4, r5    ; 9
    x"50", x"CA",   -- 1A: sw   r3, 10(r0)
    x"12", x"20",   -- 1C: sll  r4, r1        ; 10
    x"14", x"29",   -- 1E: srl  r5, r2        ; 6
    x"09", x"58",   -- 20: add  r3, r4, r5    ; 16
    x"50", x"CC",   -- 22: sw   r3, 12(r0)
    x"35", x"07",   -- 24: andi r4, r2, 7     ; 4
    x"28", x"C3",   -- 26: addi r3, r4, 3     ; 7
    x"50", x"CE",   -- 28: sw   r3, 14(r0)
    x"F0", x"00",   -- 2A: halt
    others => x"00");

-- Program 2: fibonacci loop, then multiply Fib[7] by 11 with shift and add
constant PROGRAM_2 : rom_type := (
    x"20", x"48",   -- 00: addi r1, r0, 8     ; range = 8
    x"50", x"40",   -- 02: sw   r1, 0(r0)
    x"50", x"02",   -- 04: sw   r0, 2(r0)     ; Fib[0] = 0
    x"20", x"81",   -- 06: addi r2, r0, 1
    x"50", x"84",   -- 08: sw   r2, 4(r0)     ; Fib[1] = 1
    x"20", x"C2",   -- 0A: addi r3, r0, 2     ; i = 2
    x"21", x"06",   -- 0C: addi r4, r0, 6     ; r4 = &Fib[i]
    x"06", x"6C",   -- 0E: LOOP1: slt r5, r3, r1   ; i < range ?
    x"6A", x"07",   -- 10: beq  r5, r0, DONE1 ; exit when not less
    x"49", x"BE",   -- 12: lw   r6, -2(r4)    ; Fib[i-1]
    x"49", x"FC",   -- 14: lw   r7, -4(r4)    ; Fib[i-2]
    x"0D", x"F0",   -- 16: add  r6, r6, r7
    x"59", x"80",   -- 18: sw   r6, 0(r4)
    x"26", x"C1",   -- 1A: addi r3, r3, 1     ; i++
    x"29", x"02",   -- 1C: addi r4, r4, 2
    x"9F", x"F7",   -- 1E: jmp  LOOP1
    x"40", x"50",   -- 20: DONE1: lw r1, 16(r0)    ; a = Fib[7] = 13
    x"20", x"8B",   -- 22: addi r2, r0, 11    ; b = 11
    x"00", x"18",   -- 24: add  r3, r0, r0    ; p = 0
    x"64", x"06",   -- 26: LOOP2: beq r2, r0, DONE2 ; while b != 0
    x"35", x"01",   -- 28: andi r4, r2, 1
    x"68", x"01",   -- 2A: beq  r4, r0, SKIP
    x"06", x"58",   -- 2C: add  r3, r3, r1    ; p += a
    x"12", x"08",   -- 2E: SKIP: sll r1, r1        ; a <<= 1
    x"14", x"11",   -- 30: srl  r2, r2        ; b >>= 1
    x"9F", x"F9",   -- 32: jmp  LOOP2
    x"50", x"D2",   -- 34: DONE2: sw r3, 18(r0)    ; result = 143
    x"F0", x"00",   -- 36: halt
    others => x"00");

signal even_addr, odd_addr : integer range 0 to 255;
signal Instr_1, Instr_2 : STD_LOGIC_VECTOR(15 downto 0);

begin

-- word starts at the even address, low byte is the next one
even_addr <= to_integer(unsigned(Address(7 downto 1) & '0'));
odd_addr  <= to_integer(unsigned(Address(7 downto 1) & '1'));

Instr_1 <= PROGRAM_1(even_addr) & PROGRAM_1(odd_addr);
Instr_2 <= PROGRAM_2(even_addr) & PROGRAM_2(odd_addr);

Instruction <= Instr_2 when Prog_Sel = '1' else Instr_1;

end Behavioral;
