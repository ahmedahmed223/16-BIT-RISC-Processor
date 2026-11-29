----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: regfile - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: 8 x 16 register file
--   SR1, SR2 : read addresses, async read (like the lecture REG model)
--   DR       : write address, writes on the clock edge when RegW = 1
--   reset clears all 8 registers, r0 stays 0 since programs never write it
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

entity regfile is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           RegW : in STD_LOGIC;
           SR1 : in STD_LOGIC_VECTOR (2 downto 0);
           SR2 : in STD_LOGIC_VECTOR (2 downto 0);
           DR : in STD_LOGIC_VECTOR (2 downto 0);
           Write_Data : in STD_LOGIC_VECTOR (15 downto 0);
           SR1_Data : out STD_LOGIC_VECTOR (15 downto 0);
           SR2_Data : out STD_LOGIC_VECTOR (15 downto 0));
end regfile;

architecture Behavioral of regfile is

type reg_array is array (0 to 7) of STD_LOGIC_VECTOR(15 downto 0);
signal Regs : reg_array := (others => (others => '0'));

begin

process(clk, rst)
begin
    if rst = '1' then
        Regs <= (others => (others => '0'));
    elsif rising_edge(clk) then
        if RegW = '1' then
            Regs(to_integer(unsigned(DR))) <= Write_Data;
        end if;
    end if;
end process;

-- async read
SR1_Data <= Regs(to_integer(unsigned(SR1)));
SR2_Data <= Regs(to_integer(unsigned(SR2)));

end Behavioral;
