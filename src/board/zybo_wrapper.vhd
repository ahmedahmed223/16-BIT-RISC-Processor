----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: ahmed ahmed
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: zybo_wrapper - structural
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: board I/O wrapper around cpu_top for the zybo
--   BTN0  reset
--   BTN1  step, one press = one CPU clock (debounced)
--   BTN2  viewer page, words 0-7 or words 8-15
--   BTN3  program select, Program 1 -> 2 -> 3 -> 1 (press reset after)
--   SW3   0 = step mode, 1 = run mode (slow clock, a few Hz)
--   SW2-0 memory viewer word (address = word x 2)
--   7 seg (Pmod JC / JD, same pins as Lab 3), in hex:
--         step mode: the PC, so stepping shows the branches / jumps
--         run mode:  the low byte of the selected memory word
--   LED0  HALT
--   LED1  viewer page 2 (words 8-15)
--   LED2  off = Program 1, on = Program 2, blinking = Program 3
--   LED3  blinks every CPU clock
--
-- Dependencies: cpu_top, button_conditioner, clock_divider (Lab 4),
--               SS_PoV_Driver, CLK_divider (Lab 3)
--
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - BTN3 also selects Program 3 (bubble sort)
-- Additional Comments: every value the programs leave in memory fits in a byte,
--                      so 2 digits are enough (143 shows as 8F)
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity zybo_wrapper is
    generic ( TICK_DIV : positive := 31_250_000;          -- 125 MHz / 31.25M = 4 Hz run clock
              DEBOUNCE_CYCLES : positive := 1_250_000;    -- 10 ms
              PoV_N : integer := 625000);                 -- 7 seg digit switching (same as Lab 3)
    Port ( Clk : in STD_LOGIC;
           Btn : in STD_LOGIC_VECTOR (3 downto 0);
           Sw : in STD_LOGIC_VECTOR (3 downto 0);
           Led : out STD_LOGIC_VECTOR (3 downto 0);
           SS_out : out STD_LOGIC_VECTOR (6 downto 0);
           anode : out STD_LOGIC);
end zybo_wrapper;

architecture structural of zybo_wrapper is

component cpu_top is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           Prog_Sel : in STD_LOGIC_VECTOR (2 downto 0);
           View_Address : in STD_LOGIC_VECTOR (7 downto 0);
           View_Data : out STD_LOGIC_VECTOR (15 downto 0);
           Halted : out STD_LOGIC;
           PC_Out : out STD_LOGIC_VECTOR (7 downto 0);
           Instr_Out : out STD_LOGIC_VECTOR (15 downto 0);
           State_Out : out STD_LOGIC_VECTOR (2 downto 0));
end component;

component button_conditioner is
    generic ( STABLE_CYCLES : positive := 1_250_000);
    port ( Clk : in STD_LOGIC;
           Btn : in STD_LOGIC;
           Level : out STD_LOGIC;
           Released : out STD_LOGIC);
end component;

component clock_divider is
    generic ( DIVISOR : positive := 62_500_000);
    port ( Clk : in STD_LOGIC;
           Rst : in STD_LOGIC;
           Tick : out STD_LOGIC);
end component;

component CLK_divider is
    generic( N : integer := 62500000);
    Port ( Clock_In : in STD_LOGIC;
           Clock_Out : out STD_LOGIC);
end component;

component SS_PoV_Driver is
    Port ( SS0_In : in STD_LOGIC_VECTOR (3 downto 0);
           SS1_In : in STD_LOGIC_VECTOR (3 downto 0);
           CLK: in STD_LOGIC;
           SS_out : out STD_LOGIC_VECTOR (6 downto 0);
           anode : out STD_LOGIC);
end component;

-- synced inputs (2 flip flops like Lab 4)
signal rst_s0, rst_s : STD_LOGIC := '0';
signal sw_s0, sw_s : STD_LOGIC_VECTOR(3 downto 0) := "0000";

signal step_press, page_press, prog_press, tick, pov_clk : STD_LOGIC;
signal cpu_clk, heartbeat, page, blink : STD_LOGIC := '0';
signal prog_sel : STD_LOGIC_VECTOR(1 downto 0) := "00";   -- 00 = Program 1, 01 = Program 2, 10 = Program 3
signal halted : STD_LOGIC;
signal prog_num : STD_LOGIC_VECTOR(2 downto 0);
signal view_word : STD_LOGIC_VECTOR(3 downto 0);
signal PC, show : STD_LOGIC_VECTOR(7 downto 0);
signal View_Address : STD_LOGIC_VECTOR(7 downto 0);
signal View_Data : STD_LOGIC_VECTOR(15 downto 0);

begin

SYNC: process(Clk)
begin
    if rising_edge(Clk) then
        rst_s0 <= Btn(0);  rst_s <= rst_s0;
        sw_s0  <= Sw;      sw_s  <= sw_s0;
    end if;
end process;

Step_Btn: button_conditioner generic map (STABLE_CYCLES => DEBOUNCE_CYCLES) port map (
    Clk => Clk, Btn => Btn(1), Level => open, Released => step_press);

Page_Btn: button_conditioner generic map (STABLE_CYCLES => DEBOUNCE_CYCLES) port map (
    Clk => Clk, Btn => Btn(2), Level => open, Released => page_press);

Prog_Btn: button_conditioner generic map (STABLE_CYCLES => DEBOUNCE_CYCLES) port map (
    Clk => Clk, Btn => Btn(3), Level => open, Released => prog_press);

-- slow tick for run mode
Run_Clock: clock_divider generic map (DIVISOR => TICK_DIV) port map (
    Clk => Clk, Rst => rst_s, Tick => tick);

-- CPU clock: one short pulse per step press (SW3 = 0) or per tick (SW3 = 1)
-- made in a flip flop so it never glitches
CPU_CLOCK: process(Clk)
begin
    if rising_edge(Clk) then
        cpu_clk <= '0';
        if sw_s(3) = '1' then
            if tick = '1' then
                cpu_clk <= '1';
            end if;
        elsif step_press = '1' then
            cpu_clk <= '1';
        end if;

        if page_press = '1' then
            page <= not page;
        end if;
        if prog_press = '1' then
            case prog_sel is
                when "00"   => prog_sel <= "01";
                when "01"   => prog_sel <= "10";
                when others => prog_sel <= "00";
            end case;
        end if;
        -- LED2 blink for Program 3 (flips every run tick, 2 Hz)
        if tick = '1' then
            blink <= not blink;
        end if;
    end if;
end process;

-- LED3 flips on every CPU clock so you can see it stepping
process(cpu_clk)
begin
    if rising_edge(cpu_clk) then
        heartbeat <= not heartbeat;
    end if;
end process;

-- the button picks Program 1 (000), Program 2 (001) or Program 3 (110)
with prog_sel select prog_num <=
    "000" when "00",
    "001" when "01",
    "110" when others;

CPU: cpu_top port map (
    clk => cpu_clk,
    rst => rst_s,
    Prog_Sel => prog_num,
    View_Address => View_Address,
    View_Data => View_Data,
    Halted => halted,
    PC_Out => PC,
    Instr_Out => open,
    State_Out => open);

-- memory viewer: word = page & SW2-0, byte address = word x 2
view_word <= page & sw_s(2 downto 0);
View_Address <= "000" & view_word & '0';

-- step mode shows the PC, run mode shows the memory word
show <= PC when sw_s(3) = '0' else View_Data(7 downto 0);

-- 7 seg, same parts as Lab 3
PoV_CD: CLK_divider generic map (PoV_N) port map (
    Clk, pov_clk);

Display: SS_PoV_Driver port map (
    SS0_In => show(3 downto 0),
    SS1_In => show(7 downto 4),
    CLK => pov_clk,
    SS_out => SS_out,
    anode => anode);

Led(0) <= halted;
Led(1) <= page;
Led(2) <= '1'   when prog_sel = "01" else
          blink when prog_sel = "10" else
          '0';
Led(3) <= heartbeat;

end structural;
