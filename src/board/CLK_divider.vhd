-- We are reusing this from Lab 3 Engin 341
----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 
-- Design Name: 
-- Module Name: CLK_divider - mixed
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity CLK_divider is
    generic( N : integer := 62500000);
    Port ( Clock_In : in STD_LOGIC;
           Clock_Out : out STD_LOGIC);
end CLK_divider;

architecture mixed of CLK_divider is

begin
process(Clock_In)
variable count: natural:= 0;
begin
    if (Clock_In'event) and (Clock_In = '1') then
        count := count + 1;
        if count = N then
            Clock_Out <= '1';
            count := 0;
        else 
            Clock_Out <= '0';
        end if;
    end if;

end process;

end mixed;
