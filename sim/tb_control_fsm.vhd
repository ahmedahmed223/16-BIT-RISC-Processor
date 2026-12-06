----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: tb_control_fsm - tb_control_fsm_stimulus
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: self checking testbench for the control unit (SM chart)
--   walks every path: add, lw, sw, beq taken, beq not taken, jmp, halt
--   checks the state and outputs in the middle of each clock
--   outputs packed as  "0" & state | PCSelect & RegW & MemW | "00" & Instr_Load & Halt
--
-- Dependencies: control_fsm.vhd, tb_pkg.vhd
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.tb_pkg.all;

entity tb_control_fsm is
--  Port ( );
end tb_control_fsm;

architecture tb_control_fsm_stimulus of tb_control_fsm is

component control_fsm is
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
end component;

constant T_CLK : time := 8 ns;

signal clk_s : STD_LOGIC := '0';
signal running : boolean := true;
signal rst_s : STD_LOGIC := '0';
signal Is_Jmp_s, Is_Halt_s, Is_Beq_s, Is_Bne_s, Is_Lw_s, Is_Sw_s, Zero_s : STD_LOGIC := '0';
signal PCSelect_s : STD_LOGIC_VECTOR(1 downto 0);
signal RegW_s, MemW_s, Instr_Load_s, Halt_s : STD_LOGIC;
signal State_s : STD_LOGIC_VECTOR(2 downto 0);
signal outs_s : STD_LOGIC_VECTOR(11 downto 0);

begin

UUT: control_fsm port map (
    clk => clk_s,
    rst => rst_s,
    Is_Jmp => Is_Jmp_s,
    Is_Halt => Is_Halt_s,
    Is_Beq => Is_Beq_s,
    Is_Bne => Is_Bne_s,
    Is_Lw => Is_Lw_s,
    Is_Sw => Is_Sw_s,
    Zero => Zero_s,
    PCSelect => PCSelect_s,
    RegW => RegW_s,
    MemW => MemW_s,
    Instr_Load => Instr_Load_s,
    Halt => Halt_s,
    State_Num => State_s);

clk_s <= not clk_s after T_CLK / 2 when running else '0';

outs_s <= '0' & State_s & PCSelect_s & RegW_s & MemW_s & "00" & Instr_Load_s & Halt_s;

process
    variable errors : natural := 0;

    -- check this clock, then move to the middle of the next one
    procedure expect(name : string; expected : STD_LOGIC_VECTOR(11 downto 0)) is
    begin
        check(name, outs_s, expected, errors);
        wait until falling_edge(clk_s);
    end procedure;

    procedure set_type(jmp, halt, beq, lw, sw, z : STD_LOGIC) is
    begin
        Is_Jmp_s <= jmp; Is_Halt_s <= halt; Is_Beq_s <= beq;
        Is_Lw_s <= lw;   Is_Sw_s <= sw;     Zero_s <= z;
    end procedure;

begin
    rst_s <= '1';
    wait for 2 * T_CLK;
    wait until falling_edge(clk_s);
    rst_s <= '0';

    -- add: S0 S1 S2 S3 (RegW in S3)
    set_type('0', '0', '0', '0', '0', '0');
    expect("add S0 fetch PCSelect 01 load Instr", x"042");
    expect("add S1 decode", x"1C0");
    expect("add S2 execute", x"2C0");
    expect("add S3 RegW = 1", x"3E0");

    -- lw: S0 S1 S2 S3 S4 (RegW in S4)
    set_type('0', '0', '0', '1', '0', '0');
    expect("lw S0", x"042");
    expect("lw S1", x"1C0");
    expect("lw S2", x"2C0");
    expect("lw S3 memory read", x"3C0");
    expect("lw S4 RegW = 1", x"4E0");

    -- sw: S0 S1 S2 S3 (MemW in S3)
    set_type('0', '0', '0', '0', '1', '0');
    expect("sw S0", x"042");
    expect("sw S1", x"1C0");
    expect("sw S2", x"2C0");
    expect("sw S3 MemW = 1", x"3D0");

    -- beq taken: PCSelect 10 in S2
    set_type('0', '0', '1', '0', '0', '1');
    expect("beq taken S0", x"042");
    expect("beq taken S1", x"1C0");
    expect("beq taken S2 PCSelect 10", x"280");

    -- beq not taken: PC holds (already PC + 2 from S0)
    set_type('0', '0', '1', '0', '0', '0');
    expect("beq not taken S0", x"042");
    expect("beq not taken S1", x"1C0");
    expect("beq not taken S2 PCSelect 11", x"2C0");

    -- bne (Member 2): taken when Zero = 0, the opposite of beq
    set_type('0', '0', '0', '0', '0', '0');
    Is_Bne_s <= '1';
    expect("bne taken S0", x"042");
    expect("bne taken S1", x"1C0");
    expect("bne taken S2 PCSelect 10", x"280");

    Zero_s <= '1';
    expect("bne not taken S0", x"042");
    expect("bne not taken S1", x"1C0");
    expect("bne not taken S2 PCSelect 11", x"2C0");
    Is_Bne_s <= '0';

    -- jmp: PCSelect 00 in S1
    set_type('1', '0', '0', '0', '0', '0');
    expect("jmp S0", x"042");
    expect("jmp S1 PCSelect 00", x"100");

    -- halt: S5 and stays there
    set_type('0', '1', '0', '0', '0', '0');
    expect("halt S0", x"042");
    expect("halt S1", x"1C0");
    expect("halt S5 Halt = 1", x"5C1");
    expect("halt S5 stays", x"5C1");
    expect("halt S5 stays", x"5C1");

    final_report("tb_control_fsm", errors);
    running <= false;
    wait;
end process;

end tb_control_fsm_stimulus;
