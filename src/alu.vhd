----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: alu - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: 16 bit ALU, OP picks the operation
--   OP   operation
--   0000 add
--   0001 sub
--   0010 and1
--   0011 or1
--   0100 slt  (signed)
--   0101 xor1 (Member 1 extension)
--   0110 shl  (shift left 1, 0 in)
--   0111 shr  (shift right 1, 0 in)
--   1000 sra  (Member 4 extension, shift right 1, sign bit copied in)
--   Zero = 1 when the result is 0, beq / bne use it
--   Carry / Overflow only mean something for add and sub
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    Port ( A : in STD_LOGIC_VECTOR (15 downto 0);
           B : in STD_LOGIC_VECTOR (15 downto 0);
           OP : in STD_LOGIC_VECTOR (3 downto 0);
           Result : out STD_LOGIC_VECTOR (15 downto 0);
           Zero : out STD_LOGIC;
           Carry : out STD_LOGIC;
           Overflow : out STD_LOGIC);
end alu;

architecture Behavioral of alu is

-- 17 bits so bit 16 is the carry / borrow out
signal sum17, diff17 : unsigned(16 downto 0);
signal add_o, sub_o, slt_o, res : STD_LOGIC_VECTOR (15 downto 0);
signal add_v, sub_v : STD_LOGIC;

begin

sum17  <= ('0' & unsigned(A)) + ('0' & unsigned(B));
diff17 <= ('0' & unsigned(A)) - ('0' & unsigned(B));
add_o  <= std_logic_vector(sum17(15 downto 0));
sub_o  <= std_logic_vector(diff17(15 downto 0));

-- slt is signed, -6 < 3 gives 1
slt_o <= x"0001" when signed(A) < signed(B) else x"0000";

with OP select res <=
    add_o                when "0000",
    sub_o                when "0001",
    A AND B              when "0010",
    A OR B               when "0011",
    slt_o                when "0100",
    A XOR B              when "0101",
    A(14 downto 0) & '0' when "0110",
    '0' & A(15 downto 1) when "0111",
    A(15) & A(15 downto 1) when "1000",
    (others => '0')      when others;

Result <= res;
Zero   <= '1' when res = x"0000" else '0';

-- overflow: both inputs same sign but the answer flips sign
add_v <= (A(15) XNOR B(15)) AND (add_o(15) XOR A(15));
sub_v <= (A(15) XOR B(15)) AND (sub_o(15) XOR A(15));

Carry    <= sum17(16)  when OP = "0000" else
            diff17(16) when OP = "0001" else '0';
Overflow <= add_v when OP = "0000" else
            sub_v when OP = "0001" else '0';

end Behavioral;
