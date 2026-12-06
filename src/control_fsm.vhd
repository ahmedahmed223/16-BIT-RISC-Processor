----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: control_fsm - Behavioral
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: control unit, the SM chart from the Week 1 report
--   S0 fetch       PCSelect = 01, load Instr
--   S1 decode      jmp  -> PCSelect = 00, back to S0
--                  halt -> S5
--   S2 execute     beq  -> PCSelect = 10 if taken (Zero = 1), back to S0
--   S3 memory      lw -> S4,  sw -> MemW = 1,  else RegW = 1
--   S4 load        RegW = 1
--   S5 halt        Halt = 1, stays here until reset
--   anything not listed is 0, PCSelect not listed is 11 (hold PC)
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

entity control_fsm is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           Is_Jmp : in STD_LOGIC;
           Is_Halt : in STD_LOGIC;
           Is_Beq : in STD_LOGIC;
           Is_Bne : in STD_LOGIC;
           Is_Lw : in STD_LOGIC;
           Is_Sw : in STD_LOGIC;
           Zero : in STD_LOGIC;
           PCSelect : out STD_LOGIC_VECTOR (1 downto 0);
           RegW : out STD_LOGIC;
           MemW : out STD_LOGIC;
           Instr_Load : out STD_LOGIC;
           Halt : out STD_LOGIC;
           State_Num : out STD_LOGIC_VECTOR (2 downto 0));
end control_fsm;

architecture Behavioral of control_fsm is

type state_type is (S0, S1, S2, S3, S4, S5);
signal state, next_state : state_type := S0;

begin

-- state register, async reset back to fetch
process(clk, rst)
begin
    if rst = '1' then
        state <= S0;
    elsif rising_edge(clk) then
        state <= next_state;
    end if;
end process;

-- next state and outputs
process(state, Is_Jmp, Is_Halt, Is_Beq, Is_Bne, Is_Lw, Is_Sw, Zero)
begin
    -- defaults at the top so nothing latches
    next_state <= S0;
    PCSelect   <= "11";
    RegW       <= '0';
    MemW       <= '0';
    Instr_Load <= '0';
    Halt       <= '0';

    case state is
        when S0 =>                          -- fetch
            PCSelect <= "01";
            Instr_Load <= '1';
            next_state <= S1;

        when S1 =>                          -- decode
            if Is_Jmp = '1' then
                PCSelect <= "00";
                next_state <= S0;
            elsif Is_Halt = '1' then
                next_state <= S5;
            else
                next_state <= S2;
            end if;

        when S2 =>                          -- execute
            if Is_Beq = '1' or Is_Bne = '1' then
                -- beq taken when Zero = 1, bne taken when Zero = 0
                if (Is_Beq = '1' and Zero = '1') or (Is_Bne = '1' and Zero = '0') then
                    PCSelect <= "10";
                end if;
                next_state <= S0;
            else
                next_state <= S3;
            end if;

        when S3 =>                          -- memory or write back
            if Is_Lw = '1' then
                next_state <= S4;
            elsif Is_Sw = '1' then
                MemW <= '1';
                next_state <= S0;
            else
                RegW <= '1';
                next_state <= S0;
            end if;

        when S4 =>                          -- load only
            RegW <= '1';
            next_state <= S0;

        when S5 =>                          -- halt
            Halt <= '1';
            next_state <= S5;
    end case;
end process;

-- state number for the waveform / board
with state select State_Num <=
    "000" when S0,
    "001" when S1,
    "010" when S2,
    "011" when S3,
    "100" when S4,
    "101" when S5;

end Behavioral;
