----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_regfile - tb_regfile_stimulus
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for the register file
--   write all 8 registers, read them back on both ports,
--   RegW = 0 does not write, reset clears everything
--
-- Dependencies: regfile.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.tb_pkg.all;

entity tb_regfile is
--  Port ( );
end tb_regfile;

architecture tb_regfile_stimulus of tb_regfile is

component regfile is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           RegW : in STD_LOGIC;
           SR1 : in STD_LOGIC_VECTOR (2 downto 0);
           SR2 : in STD_LOGIC_VECTOR (2 downto 0);
           DR : in STD_LOGIC_VECTOR (2 downto 0);
           Write_Data : in STD_LOGIC_VECTOR (15 downto 0);
           SR1_Data : out STD_LOGIC_VECTOR (15 downto 0);
           SR2_Data : out STD_LOGIC_VECTOR (15 downto 0));
end component;

constant T_CLK : time := 8 ns;   -- 125 MHz like the zybo clock

signal clk_s : STD_LOGIC := '0';
signal running : boolean := true;
signal rst_s, RegW_s : STD_LOGIC := '0';
signal SR1_s, SR2_s, DR_s : STD_LOGIC_VECTOR(2 downto 0) := "000";
signal Write_Data_s, SR1_Data_s, SR2_Data_s : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');

begin

UUT: regfile port map (
    clk => clk_s,
    rst => rst_s,
    RegW => RegW_s,
    SR1 => SR1_s,
    SR2 => SR2_s,
    DR => DR_s,
    Write_Data => Write_Data_s,
    SR1_Data => SR1_Data_s,
    SR2_Data => SR2_Data_s);

-- force clock, stops when the test is done
clk_s <= not clk_s after T_CLK / 2 when running else '0';

process
    variable errors : natural := 0;
begin
    rst_s <= '1';
    wait for 2 * T_CLK;
    rst_s <= '0';

    -- write r1..r7 with 0x1110, 0x2220, ... 0x7770
    for i in 1 to 7 loop
        wait until falling_edge(clk_s);
        DR_s <= std_logic_vector(to_unsigned(i, 3));
        Write_Data_s <= std_logic_vector(to_unsigned(i * 16#1110#, 16));
        RegW_s <= '1';
    end loop;
    wait until falling_edge(clk_s);
    RegW_s <= '0';

    -- read back, SR1 and SR2 at the same time
    for i in 0 to 7 loop
        SR1_s <= std_logic_vector(to_unsigned(i, 3));
        SR2_s <= std_logic_vector(to_unsigned(7 - i, 3));
        wait for 1 ns;
        check("SR1 r" & integer'image(i), SR1_Data_s, std_logic_vector(to_unsigned(i * 16#1110#, 16)), errors);
        check("SR2 r" & integer'image(7 - i), SR2_Data_s, std_logic_vector(to_unsigned((7 - i) * 16#1110#, 16)), errors);
    end loop;

    -- RegW = 0 should not change r3
    wait until falling_edge(clk_s);
    DR_s <= "011";
    Write_Data_s <= x"BEEF";
    RegW_s <= '0';
    wait until falling_edge(clk_s);
    SR1_s <= "011";
    wait for 1 ns;
    check("r3 unchanged when RegW = 0", SR1_Data_s, x"3330", errors);

    -- reset clears
    rst_s <= '1';
    wait for 1 ns;
    rst_s <= '0';
    SR1_s <= "101";
    wait for 1 ns;
    check("r5 after reset", SR1_Data_s, x"0000", errors);

    final_report("tb_regfile", errors);
    running <= false;
    wait;
end process;

end tb_regfile_stimulus;
