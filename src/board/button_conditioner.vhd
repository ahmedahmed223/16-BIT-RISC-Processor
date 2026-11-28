-- We are reusing this from Lab 4 Engin 341
library ieee;
use ieee.std_logic_1164.all;

entity button_conditioner is
    generic (
        STABLE_CYCLES : positive := 1_250_000
    );
    port (
        Clk      : in  std_logic;
        Btn      : in  std_logic;
        Level    : out std_logic;
        Released : out std_logic
    );
end button_conditioner;

architecture behavioral of button_conditioner is
    signal sync0, sync1 : std_logic := '0';
    signal stable       : std_logic := '0';
    signal count        : integer range 0 to STABLE_CYCLES := 0;
begin
    process(Clk)
    begin
        if rising_edge(Clk) then
            sync0 <= Btn;
            sync1 <= sync0;

            Released <= '0';

            if sync1 = stable then
                count <= 0;
            elsif count = STABLE_CYCLES - 1 then
                count  <= 0;
                stable <= sync1;
                if stable = '1' and sync1 = '0' then
                    Released <= '1';
                end if;
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    Level <= stable;
end behavioral;
