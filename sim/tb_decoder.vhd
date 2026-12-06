----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_decoder - tb_decoder_stimulus
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for the decoder, one of every base
--   instruction (machine code taken from Program 1 and Program 2)
--   checks the fields, sign extend, offset, decoded signals and type flags
--
-- Dependencies: decoder.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.tb_pkg.all;

entity tb_decoder is
--  Port ( );
end tb_decoder;

architecture tb_decoder_stimulus of tb_decoder is

component decoder is
    Port ( Instr : in STD_LOGIC_VECTOR (15 downto 0);
           rs : out STD_LOGIC_VECTOR (2 downto 0);
           rt : out STD_LOGIC_VECTOR (2 downto 0);
           rd : out STD_LOGIC_VECTOR (2 downto 0);
           Imm_Ext : out STD_LOGIC_VECTOR (15 downto 0);
           Offset : out STD_LOGIC_VECTOR (11 downto 0);
           DRSelect : out STD_LOGIC;
           REGorIMM : out STD_LOGIC;
           ALUorMEM : out STD_LOGIC;
           OP : out STD_LOGIC_VECTOR (3 downto 0);
           Is_Jmp : out STD_LOGIC;
           Is_Halt : out STD_LOGIC;
           Is_Beq : out STD_LOGIC;
           Is_Bne : out STD_LOGIC;
           Is_Lw : out STD_LOGIC;
           Is_Sw : out STD_LOGIC);
end component;

constant N : integer := 19;
type word_arr is array(1 to N) of STD_LOGIC_VECTOR(15 downto 0);
type b12_arr is array(1 to N) of STD_LOGIC_VECTOR(11 downto 0);
type byte_arr is array(1 to N) of STD_LOGIC_VECTOR(7 downto 0);

--   add      sub      and      or       slt      sll      srl      addi
--   andi     lw       lw(neg)  sw       beq      jmp      halt
--   xor      bne      ori      sra      (member extensions)
constant Instr_Array : word_arr := (x"0298", x"0959", x"029A", x"029B", x"066C", x"1220", x"1429", x"2045",
                                    x"3507", x"4106", x"49BE", x"5040", x"6A07", x"9FF7", x"F000",
                                    x"029D", x"723C", x"8283", x"1212");
-- "0" & rs, "0" & rt, "0" & rd
constant Field_Array : b12_arr := (x"123", x"453", x"123", x"123", x"315", x"104", x"205", x"010",
                                   x"240", x"040", x"467", x"010", x"500", x"776", x"000",
                                   x"123", x"107", x"120", x"102");
constant Imm_Array : word_arr := (x"0018", x"0019", x"001A", x"001B", x"FFEC", x"FFE0", x"FFE9", x"0005",
                                  x"0007", x"0006", x"FFFE", x"0000", x"0007", x"FFF7", x"0000",
                                  x"001D", x"FFFC", x"0003", x"0012");
constant Offset_Array : b12_arr := (x"298", x"959", x"29A", x"29B", x"66C", x"220", x"429", x"045",
                                    x"507", x"106", x"9BE", x"040", x"A07", x"FF7", x"000",
                                    x"29D", x"23C", x"283", x"212");
-- DRSelect & REGorIMM & ALUorMEM & "0" & OP
constant Dec_Array : byte_arr := (x"80", x"81", x"82", x"83", x"84", x"86", x"87", x"40",
                                  x"42", x"60", x"60", x"40", x"01", x"00", x"00",
                                  x"85", x"01", x"43", x"88");
-- "00" & Is_Jmp & Is_Halt & Is_Beq & Is_Bne & Is_Lw & Is_Sw
constant Type_Array : byte_arr := (x"00", x"00", x"00", x"00", x"00", x"00", x"00", x"00",
                                   x"00", x"02", x"02", x"01", x"08", x"20", x"10",
                                   x"00", x"04", x"00", x"00");

signal Instr_s, Imm_Ext_s : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
signal rs_s, rt_s, rd_s : STD_LOGIC_VECTOR(2 downto 0);
signal Offset_s : STD_LOGIC_VECTOR(11 downto 0);
signal OP_s : STD_LOGIC_VECTOR(3 downto 0);
signal DRSelect_s, REGorIMM_s, ALUorMEM_s : STD_LOGIC;
signal Is_Jmp_s, Is_Halt_s, Is_Beq_s, Is_Bne_s, Is_Lw_s, Is_Sw_s : STD_LOGIC;

begin

UUT: decoder port map (
    Instr => Instr_s,
    rs => rs_s,
    rt => rt_s,
    rd => rd_s,
    Imm_Ext => Imm_Ext_s,
    Offset => Offset_s,
    DRSelect => DRSelect_s,
    REGorIMM => REGorIMM_s,
    ALUorMEM => ALUorMEM_s,
    OP => OP_s,
    Is_Jmp => Is_Jmp_s,
    Is_Halt => Is_Halt_s,
    Is_Beq => Is_Beq_s,
    Is_Bne => Is_Bne_s,
    Is_Lw => Is_Lw_s,
    Is_Sw => Is_Sw_s);

process
    variable errors : natural := 0;
begin
    for i in 1 to N loop
        Instr_s <= Instr_Array(i);
        wait for 10 ns;
        check(to_hex(Instr_Array(i)) & " fields rs rt rd", '0' & rs_s & '0' & rt_s & '0' & rd_s, Field_Array(i), errors);
        check(to_hex(Instr_Array(i)) & " imm sign extended", Imm_Ext_s, Imm_Array(i), errors);
        check(to_hex(Instr_Array(i)) & " offset", Offset_s, Offset_Array(i), errors);
        check(to_hex(Instr_Array(i)) & " DRSel REGorIMM ALUorMEM 0 OP", DRSelect_s & REGorIMM_s & ALUorMEM_s & '0' & OP_s, Dec_Array(i), errors);
        check(to_hex(Instr_Array(i)) & " type jmp halt beq bne lw sw", "00" & Is_Jmp_s & Is_Halt_s & Is_Beq_s & Is_Bne_s & Is_Lw_s & Is_Sw_s, Type_Array(i), errors);
    end loop;
    final_report("tb_decoder", errors);
    wait;
end process;

end tb_decoder_stimulus;
