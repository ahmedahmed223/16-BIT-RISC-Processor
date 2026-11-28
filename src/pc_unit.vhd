----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: pc_unit - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: instruction fetch unit, PC register + MUX 4
--   PCSelect  next PC
--   00        PC_Jump   = PC + offset x 2
--   01        PC + 2
--   10        PC_Branch = PC + imm x 2
--   11        hold (PC stays the same)
--   after fetch (S0) the PC already holds the instruction address + 2,
--   so the branch / jump adders only add the offset x 2
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: 8 bit address, so the adds wrap around at 256
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pc_unit is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           PCSelect : in STD_LOGIC_VECTOR (1 downto 0);
           Imm_Ext : in STD_LOGIC_VECTOR (15 downto 0);
           Offset : in STD_LOGIC_VECTOR (11 downto 0);
           PC : out STD_LOGIC_VECTOR (7 downto 0));
end pc_unit;

architecture Behavioral of pc_unit is

signal PC_reg, PC_plus2, PC_Branch, PC_Jump, Next_PC : STD_LOGIC_VECTOR(7 downto 0);

begin

PC_plus2 <= std_logic_vector(unsigned(PC_reg) + 2);

-- x 2 is a shift left by 1, only the low 7 bits matter since the address is 8 bits
PC_Branch <= std_logic_vector(unsigned(PC_reg) + unsigned(Imm_Ext(6 downto 0) & '0'));
PC_Jump   <= std_logic_vector(unsigned(PC_reg) + unsigned(Offset(6 downto 0) & '0'));

-- MUX 4
with PCSelect select Next_PC <=
    PC_Jump   when "00",
    PC_plus2  when "01",
    PC_Branch when "10",
    PC_reg    when others;

process(clk, rst)
begin
    if rst = '1' then
        PC_reg <= x"00";
    elsif rising_edge(clk) then
        PC_reg <= Next_PC;
    end if;
end process;

PC <= PC_reg;

end Behavioral;
