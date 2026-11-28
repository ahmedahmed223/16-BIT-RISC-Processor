----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: data_mem - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: data memory, 256 x 8 (byte addressable, 8 bit address)
--   a 16 bit word is 2 bytes, high byte at the even address (big endian)
--   async read, sync write on the rising edge when MemW = 1
--   second read only port (View_Address / View_Data) for the zybo
--   memory viewer and for check_mem in the testbenches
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

entity data_mem is
    Port ( clk : in STD_LOGIC;
           MemW : in STD_LOGIC;
           Address : in STD_LOGIC_VECTOR (7 downto 0);
           Write_Data : in STD_LOGIC_VECTOR (15 downto 0);
           Read_Data : out STD_LOGIC_VECTOR (15 downto 0);
           View_Address : in STD_LOGIC_VECTOR (7 downto 0);
           View_Data : out STD_LOGIC_VECTOR (15 downto 0));
end data_mem;

architecture Behavioral of data_mem is

type ram_type is array (0 to 255) of STD_LOGIC_VECTOR(7 downto 0);
signal RAM : ram_type := (others => x"00");

signal even_addr, odd_addr, view_even, view_odd : integer range 0 to 255;

begin

even_addr <= to_integer(unsigned(Address(7 downto 1) & '0'));
odd_addr  <= to_integer(unsigned(Address(7 downto 1) & '1'));
view_even <= to_integer(unsigned(View_Address(7 downto 1) & '0'));
view_odd  <= to_integer(unsigned(View_Address(7 downto 1) & '1'));

process(clk)
begin
    if rising_edge(clk) then
        if MemW = '1' then
            RAM(even_addr) <= Write_Data(15 downto 8);
            RAM(odd_addr)  <= Write_Data(7 downto 0);
        end if;
    end if;
end process;

-- async reads
Read_Data <= RAM(even_addr) & RAM(odd_addr);
View_Data <= RAM(view_even) & RAM(view_odd);

end Behavioral;
