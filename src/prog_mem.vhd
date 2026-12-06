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
--   Prog_Sel picks the program:
--     000 = Program 1, 001 = Program 2
--     010 = xor test, 011 = bne test, 100 = ori test, 101 = sra test
--     110 = Program 3 (bonus, bubble sort)
--   (the zybo button steps through Program 1, 2 and 3, so all three run without a new bitstream)
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - extension test programs added
-- Revision 0.03 - Program 3 (bubble sort) added
-- Additional Comments: machine code is the same as the Week 1 report
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity prog_mem is
    Port ( Prog_Sel : in STD_LOGIC_VECTOR (2 downto 0);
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

-- xor test (Member 1): 0000 rs rt rd 101
constant XOR_TEST : rom_type := (
    x"20", x"4C",   -- 00: addi r1, r0, 12    ; 0x000C
    x"20", x"8A",   -- 02: addi r2, r0, 10    ; 0x000A
    x"02", x"9D",   -- 04: xor  r3, r1, r2    ; 12 xor 10 = 6 (or would give 14)
    x"50", x"C0",   -- 06: sw   r3, 0(r0)     ; mem[0] = 6
    x"21", x"3F",   -- 08: addi r4, r0, -1    ; 0xFFFF
    x"03", x"2D",   -- 0A: xor  r5, r1, r4    ; flips every bit, 0xFFF3
    x"51", x"42",   -- 0C: sw   r5, 2(r0)     ; mem[2] = 0xFFF3
    x"06", x"B5",   -- 0E: xor  r6, r3, r2    ; 6 xor 10 = 12, undoes the first xor
    x"51", x"84",   -- 10: sw   r6, 4(r0)     ; mem[4] = 12
    x"F0", x"00",   -- 12: halt
    others => x"00");

-- bne test (Member 2): 0111 rs rt imm, taken when rs /= rt
constant BNE_TEST : rom_type := (
    x"20", x"43",   -- 00: addi r1, r0, 3     ; count = 3
    x"24", x"85",   -- 02: LOOP: addi r2, r2, 5    ; sum += 5
    x"26", x"C1",   -- 04: addi r3, r3, 1     ; loops++
    x"22", x"7F",   -- 06: addi r1, r1, -1    ; count--
    x"72", x"3C",   -- 08: bne  r1, r0, LOOP  ; taken 2 times, offset -4
    x"50", x"80",   -- 0A: sw   r2, 0(r0)     ; mem[0] = 15
    x"50", x"C2",   -- 0C: sw   r3, 2(r0)     ; mem[2] = 3
    x"76", x"C1",   -- 0E: bne  r3, r3, NEXT  ; equal, not taken
    x"21", x"07",   -- 10: addi r4, r0, 7     ; runs
    x"78", x"01",   -- 12: NEXT: bne r4, r0, OVER ; 7 /= 0, taken
    x"21", x"09",   -- 14: addi r4, r0, 9     ; skipped
    x"51", x"04",   -- 16: OVER: sw r4, 4(r0)     ; mem[4] = 7
    x"F0", x"00",   -- 18: halt
    others => x"00");

-- ori test (Member 3): 1000 rs rt imm, imm is sign extended
constant ORI_TEST : rom_type := (
    x"20", x"4C",   -- 00: addi r1, r0, 12    ; 0x000C
    x"82", x"83",   -- 02: ori  r2, r1, 3     ; 12 or 3 = 15
    x"50", x"80",   -- 04: sw   r2, 0(r0)     ; mem[0] = 15
    x"80", x"C5",   -- 06: ori  r3, r0, 5     ; load a constant, 5
    x"50", x"C2",   -- 08: sw   r3, 2(r0)     ; mem[2] = 5
    x"83", x"30",   -- 0A: ori  r4, r1, -16   ; 0xFFF0 or 0x000C = 0xFFFC
    x"51", x"04",   -- 0C: sw   r4, 4(r0)     ; mem[4] = 0xFFFC
    x"83", x"40",   -- 0E: ori  r5, r1, 0     ; copy, 12
    x"51", x"46",   -- 10: sw   r5, 6(r0)     ; mem[6] = 12
    x"F0", x"00",   -- 12: halt
    others => x"00");

-- sra test (Member 4): 0001 rs 000 rd 010
constant SRA_TEST : rom_type := (
    x"20", x"78",   -- 00: addi r1, r0, -8    ; 0xFFF8
    x"12", x"12",   -- 02: sra  r2, r1        ; -8 / 2 = -4, 0xFFFC
    x"50", x"80",   -- 04: sw   r2, 0(r0)     ; mem[0] = 0xFFFC
    x"12", x"19",   -- 06: srl  r3, r1        ; 0 in, 0x7FFC (to compare)
    x"50", x"C2",   -- 08: sw   r3, 2(r0)     ; mem[2] = 0x7FFC
    x"21", x"0C",   -- 0A: addi r4, r0, 12
    x"18", x"2A",   -- 0C: sra  r5, r4        ; positive, same as srl, 6
    x"51", x"44",   -- 0E: sw   r5, 4(r0)     ; mem[4] = 6
    x"21", x"BF",   -- 10: addi r6, r0, -1    ; 0xFFFF
    x"1C", x"3A",   -- 12: sra  r7, r6        ; -1 stays -1, 0xFFFF
    x"51", x"C6",   -- 14: sw   r7, 6(r0)     ; mem[6] = 0xFFFF
    x"F0", x"00",   -- 16: halt
    others => x"00");

-- Program 3 (bonus): bubble sort of 6 words, {9, 3, 14, 1, 7, 5} -> {1, 3, 5, 7, 9, 14}
--   r1 = end (address of the last word still unsorted), r2 = p, r3 = A[p], r4 = A[p+1]
--   nested loops built from slt, beq and jmp, the same as Program 2
constant PROGRAM_3 : rom_type := (
    x"20", x"49",   -- 00: addi r1, r0, 9     ; load the starting values
    x"50", x"40",   -- 02: sw   r1, 0(r0)     ; mem[0] = 9
    x"20", x"43",   -- 04: addi r1, r0, 3
    x"50", x"42",   -- 06: sw   r1, 2(r0)     ; mem[2] = 3
    x"20", x"4E",   -- 08: addi r1, r0, 14
    x"50", x"44",   -- 0A: sw   r1, 4(r0)     ; mem[4] = 14
    x"20", x"41",   -- 0C: addi r1, r0, 1
    x"50", x"46",   -- 0E: sw   r1, 6(r0)     ; mem[6] = 1
    x"20", x"47",   -- 10: addi r1, r0, 7
    x"50", x"48",   -- 12: sw   r1, 8(r0)     ; mem[8] = 7
    x"20", x"45",   -- 14: addi r1, r0, 5
    x"50", x"4A",   -- 16: sw   r1, 10(r0)    ; mem[10] = 5
    x"20", x"4A",   -- 18: addi r1, r0, 10    ; end = 10 (last word)
    x"00", x"6C",   -- 1A: OUTER: slt r5, r0, r1   ; 0 < end ?
    x"6A", x"0D",   -- 1C: beq  r5, r0, DONE  ; end = 0: sorted
    x"00", x"10",   -- 1E: add  r2, r0, r0    ; p = 0
    x"04", x"6C",   -- 20: INNER: slt r5, r2, r1   ; p < end ?
    x"6A", x"08",   -- 22: beq  r5, r0, NEXT  ; pass done
    x"44", x"C0",   -- 24: lw   r3, 0(r2)     ; A[p]
    x"45", x"02",   -- 26: lw   r4, 2(r2)     ; A[p+1]
    x"08", x"EC",   -- 28: slt  r5, r4, r3    ; A[p+1] < A[p] ?
    x"6A", x"02",   -- 2A: beq  r5, r0, NOSWAP
    x"55", x"00",   -- 2C: sw   r4, 0(r2)     ; swap
    x"54", x"C2",   -- 2E: sw   r3, 2(r2)
    x"24", x"82",   -- 30: NOSWAP: addi r2, r2, 2  ; p = p + 2
    x"9F", x"F6",   -- 32: jmp  INNER
    x"22", x"7E",   -- 34: NEXT: addi r1, r1, -2   ; end = end - 2
    x"9F", x"F1",   -- 36: jmp  OUTER
    x"F0", x"00",   -- 38: DONE: halt
    others => x"00");

signal even_addr, odd_addr : integer range 0 to 255;
signal Instr_1, Instr_2, Instr_3, Instr_Xor, Instr_Bne, Instr_Ori, Instr_Sra : STD_LOGIC_VECTOR(15 downto 0);

begin

-- word starts at the even address, low byte is the next one
even_addr <= to_integer(unsigned(Address(7 downto 1) & '0'));
odd_addr  <= to_integer(unsigned(Address(7 downto 1) & '1'));

Instr_1   <= PROGRAM_1(even_addr) & PROGRAM_1(odd_addr);
Instr_2   <= PROGRAM_2(even_addr) & PROGRAM_2(odd_addr);
Instr_3   <= PROGRAM_3(even_addr) & PROGRAM_3(odd_addr);
Instr_Xor <= XOR_TEST(even_addr) & XOR_TEST(odd_addr);
Instr_Bne <= BNE_TEST(even_addr) & BNE_TEST(odd_addr);
Instr_Ori <= ORI_TEST(even_addr) & ORI_TEST(odd_addr);
Instr_Sra <= SRA_TEST(even_addr) & SRA_TEST(odd_addr);

with Prog_Sel select Instruction <=
    Instr_1         when "000",
    Instr_2         when "001",
    Instr_Xor       when "010",
    Instr_Bne       when "011",
    Instr_Ori       when "100",
    Instr_Sra       when "101",
    Instr_3         when "110",
    (others => '0') when others;

end Behavioral;
