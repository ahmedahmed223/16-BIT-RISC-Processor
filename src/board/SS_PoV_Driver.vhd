-- We are reusing this from Lab 3 Engin 341
----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 
-- Design Name: 
-- Module Name: SS_PoV_Driver - mixed
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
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

entity Seven_Segment_Driver is
    Port ( Input : in STD_LOGIC_VECTOR (3 downto 0);
           Output : out STD_LOGIC_VECTOR (6 downto 0));
end Seven_Segment_Driver;

architecture Dataflow of Seven_Segment_Driver is

begin

with Input select
Output <=
    "0111111" when "0000",
    "0000110" when "0001",
    "1011011" when "0010",
    "1001111" when "0011",
    "1100110" when "0100",
    "1101101" when "0101",
    "1111101" when "0110",
    "0000111" when "0111",
    "1111111" when "1000",
    "1100111" when "1001",
    "1110111" when "1010",
    "1111100" when "1011",
    "0111001" when "1100",
    "1011110" when "1101",
    "1111001" when "1110",
    "1110001" when "1111",
    "0000000" when others;

end Dataflow;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity SS_PoV_Driver is
    Port ( SS0_In : in STD_LOGIC_VECTOR (3 downto 0);
           SS1_In : in STD_LOGIC_VECTOR (3 downto 0);
           CLK: in STD_LOGIC;
           SS_out : out STD_LOGIC_VECTOR (6 downto 0);
           anode : out STD_LOGIC);
end SS_PoV_Driver;

architecture mixed of SS_PoV_Driver is
component Seven_Segment_Driver is
    Port ( Input : in STD_LOGIC_VECTOR (3 downto 0);
           Output : out STD_LOGIC_VECTOR (6 downto 0));
end component;

signal CLK_signal: STD_LOGIC := '0';
signal Mux_Out: STD_LOGIC_VECTOR(3 downto 0);

begin
process(CLK)
begin
    if (CLK'event) and (CLK = '1') then
        CLK_Signal <= not CLK_Signal;
    end if;
    anode <= CLK_Signal; 
end process;
with CLK_Signal select
    Mux_Out <= SS0_In when '0',
               SS1_In when '1',
               "UUUU" when others;
SS_Display: Seven_Segment_Driver port map(
    Input => Mux_Out,
    Output => SS_Out);
end mixed;
