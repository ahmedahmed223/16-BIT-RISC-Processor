----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: ahmed ahmed
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_zybo_wrapper - sim
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for the board wrapper
--   small generics so it runs fast (tick every 4 clocks, debounce 3, PoV 5)
--   step button (display shows the PC), run mode until the HALT LED, memory viewer on the 7 seg,
--   viewer page button, program select button (Program 1, Program 2, then Program 3)
--
-- Dependencies: zybo_wrapper.vhd (and everything under it), tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Program 3 (bubble sort) run added
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.tb_pkg.all;

entity tb_zybo_wrapper is
--  Port ( );
end tb_zybo_wrapper;

architecture sim of tb_zybo_wrapper is

component zybo_wrapper is
    generic ( TICK_DIV : positive := 31_250_000;
              DEBOUNCE_CYCLES : positive := 1_250_000;
              PoV_N : integer := 625000);
    Port ( Clk : in STD_LOGIC;
           Btn : in STD_LOGIC_VECTOR (3 downto 0);
           Sw : in STD_LOGIC_VECTOR (3 downto 0);
           Led : out STD_LOGIC_VECTOR (3 downto 0);
           SS_out : out STD_LOGIC_VECTOR (6 downto 0);
           anode : out STD_LOGIC);
end component;

constant T_CLK : time := 8 ns;

-- same table as Seven_Segment_Driver (Lab 3)
type seg_arr is array(0 to 15) of STD_LOGIC_VECTOR(6 downto 0);
constant SEG : seg_arr := ("0111111", "0000110", "1011011", "1001111", "1100110", "1101101", "1111101", "0000111",
                           "1111111", "1100111", "1110111", "1111100", "0111001", "1011110", "1111001", "1110001");

type int_arr is array(0 to 7) of natural;
constant P1_Mem : int_arr := (5, 12, 17, 13, 4, 9, 16, 7);
-- Program 3 sorted array (words 0-5)
constant P3_Mem : int_arr := (1, 3, 5, 7, 9, 14, 0, 0);

signal Clk_s : STD_LOGIC := '0';
signal running : boolean := true;
signal Btn_s, Sw_s, Led_s : STD_LOGIC_VECTOR(3 downto 0) := "0000";
signal SS_out_s : STD_LOGIC_VECTOR(6 downto 0);
signal anode_s : STD_LOGIC;

begin

UUT: zybo_wrapper
    generic map ( TICK_DIV => 4, DEBOUNCE_CYCLES => 3, PoV_N => 5 )
    port map (
        Clk => Clk_s, Btn => Btn_s, Sw => Sw_s,
        Led => Led_s, SS_out => SS_out_s, anode => anode_s);

Clk_s <= not Clk_s after T_CLK / 2 when running else '0';

STIM: process
    variable errors : natural := 0;
    variable shown : natural;

    -- 7 seg pattern back to a hex digit, 99 if it is not a digit
    function decode(s : STD_LOGIC_VECTOR(6 downto 0)) return natural is
    begin
        for i in 0 to 15 loop
            if s = SEG(i) then
                return i;
            end if;
        end loop;
        return 99;
    end function;

    -- read both digits off the display (anode 0 = low digit, 1 = high digit)
    procedure read_display(variable value : out natural) is
        variable lo, hi : natural;
    begin
        wait until anode_s = '0';
        wait for 3 * T_CLK;
        lo := decode(SS_out_s);
        wait until anode_s = '1';
        wait for 3 * T_CLK;
        hi := decode(SS_out_s);
        value := hi * 16 + lo;
    end procedure;

    procedure press(b : natural) is
    begin
        Btn_s(b) <= '1';
        wait for 10 * T_CLK;
        Btn_s(b) <= '0';
        wait for 10 * T_CLK;
    end procedure;

    procedure do_reset is
    begin
        Btn_s(0) <= '1';
        wait for 10 * T_CLK;
        Btn_s(0) <= '0';
        wait for 10 * T_CLK;
    end procedure;

    procedure check_led(i : natural; expected : STD_LOGIC; name : string) is
    begin
        if Led_s(i) /= expected then
            report "FAIL " & name severity error;
            errors := errors + 1;
        else
            report "pass " & name;
        end if;
    end procedure;

    procedure wait_for_halt(name : string) is
    begin
        for i in 1 to 20000 loop
            exit when Led_s(0) = '1';
            wait until rising_edge(Clk_s);
        end loop;
        check_led(0, '1', name & " HALT LED on");
    end procedure;

    -- step mode: the display should show the PC
    procedure check_pc(expected : natural; name : string) is
    begin
        read_display(shown);
        if shown /= expected then
            report "FAIL " & name & ": display shows " & integer'image(shown)
                   & ", expected PC " & integer'image(expected) severity error;
            errors := errors + 1;
        else
            report "pass " & name & " (display = PC = " & integer'image(shown) & ")";
        end if;
    end procedure;

    -- set the viewer switches, keep SW3 (run mode) as it is
    procedure view(word : natural; expected : natural) is
    begin
        Sw_s(2 downto 0) <= std_logic_vector(to_unsigned(word mod 8, 3));
        wait for 10 * T_CLK;
        read_display(shown);
        if shown /= expected then
            report "FAIL viewer word " & integer'image(word) & " shows " & integer'image(shown)
                   & ", expected " & integer'image(expected) severity error;
            errors := errors + 1;
        else
            report "pass viewer word " & integer'image(word) & " (address " & integer'image(2 * word)
                   & ") shows " & integer'image(shown);
        end if;
    end procedure;

begin
    -- step mode, Program 1
    Sw_s <= "0000";
    do_reset;
    check_led(0, '0', "HALT LED off after reset");
    check_led(2, '0', "Program 1 selected");
    check_pc(0, "step mode after reset");
    press(1);
    check_led(3, '1', "step 1, CPU clock LED flips");
    check_pc(2, "step 1 (S0 fetch, PC + 2)");
    press(1);
    check_led(3, '0', "step 2, CPU clock LED flips back");
    press(1);
    press(1);
    check_pc(2, "steps 2-4 (S1 S2 S3), PC holds");
    press(1);
    check_pc(4, "step 5 (next fetch)");
    check_led(0, '0', "not halted after 5 steps");

    -- run mode until HALT
    Sw_s(3) <= '1';
    wait_for_halt("Program 1");
    for i in 0 to 7 loop
        view(i, P1_Mem(i));
    end loop;

    -- Program 2: select it, reset, run
    press(3);
    check_led(2, '1', "Program 2 selected");
    do_reset;
    check_led(0, '0', "HALT LED off after reset");
    wait_for_halt("Program 2");
    view(0, 8);
    view(7, 8);       -- Fib[6] at address 14
    press(2);
    check_led(1, '1', "viewer page 2 (words 8-15)");
    view(8, 13);      -- Fib[7] at address 16
    view(9, 143);     -- result at address 18, shows 8F

    -- Program 3: select it, reset, run (LED2 blinks)
    press(3);
    check_led(1, '1', "still on viewer page 2");
    press(2);
    check_led(1, '0', "viewer back to page 1 (words 0-7)");
    do_reset;
    check_led(0, '0', "HALT LED off after reset");
    wait until Led_s(2)'event for 40 * T_CLK;
    if Led_s(2)'event then
        report "pass Program 3 selected (LED2 blinking)";
    else
        report "FAIL Program 3 selected, LED2 is not blinking" severity error;
        errors := errors + 1;
    end if;
    wait_for_halt("Program 3");
    for i in 0 to 5 loop
        view(i, P3_Mem(i));
    end loop;

    final_report("tb_zybo_wrapper", errors);
    running <= false;
    wait;
end process;

end sim;
