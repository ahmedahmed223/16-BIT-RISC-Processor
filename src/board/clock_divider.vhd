-- We are reusing this from Lab 4 Engin 341
library ieee;
use ieee.std_logic_1164.all;

entity clock_divider is
    generic (
        DIVISOR : positive := 62_500_000
    );
    port (
        Clk  : in  std_logic;
        Rst  : in  std_logic;   -- synchronous, active high
        Tick : out std_logic    -- 1 clock wide pulse
    );
end clock_divider;

architecture behavioral of clock_divider is
    signal count : integer range 0 to DIVISOR - 1 := 0;
begin
    process(Clk)
    begin
        if rising_edge(Clk) then
            if Rst = '1' then
                count <= 0;
                Tick  <= '0';
            elsif count = DIVISOR - 1 then
                count <= 0;
                Tick  <= '1';
            else
                count <= count + 1;
                Tick  <= '0';
            end if;
        end if;
    end process;
end behavioral;
