----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: decoder - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: instruction decode unit
--   splits the fields:  15-12 opcode | 11-9 rs | 8-6 rt | 5-3 rd | 2-0 funct
--                       imm = 5-0 (sign extended), offset = 11-0 (jmp)
--   sets the decoded signals from the control signals summary table:
--   DRSelect (MUX 1), REGorIMM (MUX 2), OP, ALUorMEM (MUX 3)
--   and tells the SM chart what kind of instruction it is
--   (the timed signals PCSelect, RegW, MemW come from control_fsm)
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: member extensions: xor (funct 101), sra (funct 010),
--   bne (opcode 0111), ori (opcode 1000)
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity decoder is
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
end decoder;

architecture Behavioral of decoder is

signal opcode : STD_LOGIC_VECTOR(3 downto 0);
signal funct : STD_LOGIC_VECTOR(2 downto 0);

begin

opcode <= Instr(15 downto 12);
funct  <= Instr(2 downto 0);

rs <= Instr(11 downto 9);
rt <= Instr(8 downto 6);
rd <= Instr(5 downto 3);
Offset <= Instr(11 downto 0);

-- sign extend, copy bit 5 into the top 10 bits
Imm_Ext(15 downto 6) <= (others => Instr(5));
Imm_Ext(5 downto 0)  <= Instr(5 downto 0);

process(opcode, funct)
begin
    -- defaults so nothing latches
    DRSelect <= '0';
    REGorIMM <= '0';
    ALUorMEM <= '0';
    OP       <= "0000";
    Is_Jmp   <= '0';
    Is_Halt  <= '0';
    Is_Beq   <= '0';
    Is_Bne   <= '0';
    Is_Lw    <= '0';
    Is_Sw    <= '0';

    case opcode is
        when "0000" =>              -- R-format math, funct picks the op
            DRSelect <= '1';
            case funct is
                when "000"  => OP <= "0000";   -- add
                when "001"  => OP <= "0001";   -- sub
                when "010"  => OP <= "0010";   -- and1
                when "011"  => OP <= "0011";   -- or1
                when "100"  => OP <= "0100";   -- slt
                when "101"  => OP <= "0101";   -- xor -> xor1
                when others => OP <= "0000";
            end case;
        when "0001" =>              -- R-format shifts, rt not used
            DRSelect <= '1';
            case funct is
                when "000"  => OP <= "0110";   -- sll -> shl
                when "001"  => OP <= "0111";   -- srl -> shr
                when "010"  => OP <= "1000";   -- sra
                when others => OP <= "0000";
            end case;
        when "0010" =>              -- addi
            REGorIMM <= '1';
            OP <= "0000";
        when "0011" =>              -- andi
            REGorIMM <= '1';
            OP <= "0010";
        when "0100" =>              -- lw, address = rs + imm
            REGorIMM <= '1';
            ALUorMEM <= '1';
            OP <= "0000";
            Is_Lw <= '1';
        when "0101" =>              -- sw, address = rs + imm
            REGorIMM <= '1';
            OP <= "0000";
            Is_Sw <= '1';
        when "0110" =>              -- beq, ALU does rs - rt
            OP <= "0001";
            Is_Beq <= '1';
        when "0111" =>              -- bne, same ALU work as beq
            OP <= "0001";
            Is_Bne <= '1';
        when "1000" =>              -- ori, same as andi but OR
            REGorIMM <= '1';
            OP <= "0011";
        when "1001" =>              -- jmp
            Is_Jmp <= '1';
        when "1111" =>              -- halt
            Is_Halt <= '1';
        when others =>
            null;
    end case;
end process;

end Behavioral;
