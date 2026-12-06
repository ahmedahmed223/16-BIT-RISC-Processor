----------------------------------------------------------------------------------
-- Company: umass boston
-- Engineer: 
--
-- Create Date: 11/25/2026
-- Design Name: 16-bit RISC Processor
-- Module Name: cpu_top - structural
-- Project Name: ENGIN 341 Final Project
-- Target Devices: Zybo (xc7z010clg400-1)
-- Tool Versions: Vivado 2025.2
-- Description: whole processor, the datapath from the Week 1 report
--   PC -> program memory -> Instr register -> decoder / registers
--   MUX 1 (DRSelect)  picks rt or rd as the destination register
--   MUX 2 (REGorIMM)  picks SR2 data or the immediate for the ALU
--   MUX 3 (ALUorMEM)  picks the ALU result or memory data to write back
--   MUX 4 (PCSelect)  is inside pc_unit
--   Prog_Sel picks the program (see prog_mem): 000 Program 1, 001 Program 2,
--   010 to 101 the extension tests (xor, bne, ori, sra)
--   View_Address / View_Data is the memory viewer port (testbench + zybo)
--   PC_Out, Instr_Out, State_Out are only for the waveform / board
--
-- Dependencies: pc_unit, prog_mem, decoder, control_fsm, regfile, alu, data_mem
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity cpu_top is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           Prog_Sel : in STD_LOGIC_VECTOR (2 downto 0);
           View_Address : in STD_LOGIC_VECTOR (7 downto 0);
           View_Data : out STD_LOGIC_VECTOR (15 downto 0);
           Halted : out STD_LOGIC;
           PC_Out : out STD_LOGIC_VECTOR (7 downto 0);
           Instr_Out : out STD_LOGIC_VECTOR (15 downto 0);
           State_Out : out STD_LOGIC_VECTOR (2 downto 0));
end cpu_top;

architecture structural of cpu_top is

component pc_unit is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           PCSelect : in STD_LOGIC_VECTOR (1 downto 0);
           Imm_Ext : in STD_LOGIC_VECTOR (15 downto 0);
           Offset : in STD_LOGIC_VECTOR (11 downto 0);
           PC : out STD_LOGIC_VECTOR (7 downto 0));
end component;

component prog_mem is
    Port ( Prog_Sel : in STD_LOGIC_VECTOR (2 downto 0);
           Address : in STD_LOGIC_VECTOR (7 downto 0);
           Instruction : out STD_LOGIC_VECTOR (15 downto 0));
end component;

component decoder is
    Port ( Instr : in STD_LOGIC_VECTOR (15 downto 0);
           rs : out STD_LOGIC_VECTOR (2 downto 0);
           rt : out STD_LOGIC_VECTOR (2 downto 0);
           rd : out STD_LOGIC_VECTOR (2 downto 0);
           Imm_Ext : out STD_LOGIC_VECTOR (15 downto 0);
           Offset : out STD_LOGIC_VECTOR (11 downto 0);
           DRSelect : out STD_LOGIC;
           REGorIMM : out STD_LOGIC;
           ALUorMEM : out STD_LOGIC;
           OP : out STD_LOGIC_VECTOR (3 downto 0);
           Is_Jmp : out STD_LOGIC;
           Is_Halt : out STD_LOGIC;
           Is_Beq : out STD_LOGIC;
           Is_Bne : out STD_LOGIC;
           Is_Lw : out STD_LOGIC;
           Is_Sw : out STD_LOGIC);
end component;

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

component alu is
    Port ( A : in STD_LOGIC_VECTOR (15 downto 0);
           B : in STD_LOGIC_VECTOR (15 downto 0);
           OP : in STD_LOGIC_VECTOR (3 downto 0);
           Result : out STD_LOGIC_VECTOR (15 downto 0);
           Zero : out STD_LOGIC;
           Carry : out STD_LOGIC;
           Overflow : out STD_LOGIC);
end component;

component data_mem is
    Port ( clk : in STD_LOGIC;
           MemW : in STD_LOGIC;
           Address : in STD_LOGIC_VECTOR (7 downto 0);
           Write_Data : in STD_LOGIC_VECTOR (15 downto 0);
           Read_Data : out STD_LOGIC_VECTOR (15 downto 0);
           View_Address : in STD_LOGIC_VECTOR (7 downto 0);
           View_Data : out STD_LOGIC_VECTOR (15 downto 0));
end component;

-- control signals (names from the Week 1 report)
signal PCSelect : STD_LOGIC_VECTOR(1 downto 0);
signal DRSelect, REGorIMM, ALUorMEM, RegW, MemW, Instr_Load, Zero : STD_LOGIC;
signal OP : STD_LOGIC_VECTOR(3 downto 0);
signal Is_Jmp, Is_Halt, Is_Beq, Is_Bne, Is_Lw, Is_Sw : STD_LOGIC;

-- datapath
signal PC : STD_LOGIC_VECTOR(7 downto 0);
signal Mem_Instr, Instr : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
signal rs, rt, rd, DR : STD_LOGIC_VECTOR(2 downto 0);
signal Imm_Ext, SR1_Data, SR2_Data, ALU_B, ALU_Result, Mem_Data, Reg_In : STD_LOGIC_VECTOR(15 downto 0);
signal Offset : STD_LOGIC_VECTOR(11 downto 0);

begin

Fetch: pc_unit port map (
    clk => clk,
    rst => rst,
    PCSelect => PCSelect,
    Imm_Ext => Imm_Ext,
    Offset => Offset,
    PC => PC);

PMem: prog_mem port map (
    Prog_Sel => Prog_Sel,
    Address => PC,
    Instruction => Mem_Instr);

-- Instr register, only loads in S0 so the instruction stays until the next fetch
process(clk, rst)
begin
    if rst = '1' then
        Instr <= (others => '0');
    elsif rising_edge(clk) then
        if Instr_Load = '1' then
            Instr <= Mem_Instr;
        end if;
    end if;
end process;

Decode: decoder port map (
    Instr => Instr,
    rs => rs,
    rt => rt,
    rd => rd,
    Imm_Ext => Imm_Ext,
    Offset => Offset,
    DRSelect => DRSelect,
    REGorIMM => REGorIMM,
    ALUorMEM => ALUorMEM,
    OP => OP,
    Is_Jmp => Is_Jmp,
    Is_Halt => Is_Halt,
    Is_Beq => Is_Beq,
    Is_Bne => Is_Bne,
    Is_Lw => Is_Lw,
    Is_Sw => Is_Sw);

Control: control_fsm port map (
    clk => clk,
    rst => rst,
    Is_Jmp => Is_Jmp,
    Is_Halt => Is_Halt,
    Is_Beq => Is_Beq,
    Is_Bne => Is_Bne,
    Is_Lw => Is_Lw,
    Is_Sw => Is_Sw,
    Zero => Zero,
    PCSelect => PCSelect,
    RegW => RegW,
    MemW => MemW,
    Instr_Load => Instr_Load,
    Halt => Halted,
    State_Num => State_Out);

-- MUX 1
DR <= rd when DRSelect = '1' else rt;

Registers: regfile port map (
    clk => clk,
    rst => rst,
    RegW => RegW,
    SR1 => rs,
    SR2 => rt,
    DR => DR,
    Write_Data => Reg_In,
    SR1_Data => SR1_Data,
    SR2_Data => SR2_Data);

-- MUX 2
ALU_B <= Imm_Ext when REGorIMM = '1' else SR2_Data;

Execute: alu port map (
    A => SR1_Data,
    B => ALU_B,
    OP => OP,
    Result => ALU_Result,
    Zero => Zero,
    Carry => open,
    Overflow => open);

DMem: data_mem port map (
    clk => clk,
    MemW => MemW,
    Address => ALU_Result(7 downto 0),
    Write_Data => SR2_Data,
    Read_Data => Mem_Data,
    View_Address => View_Address,
    View_Data => View_Data);

-- MUX 3
Reg_In <= Mem_Data when ALUorMEM = '1' else ALU_Result;

PC_Out <= PC;
Instr_Out <= Instr;

end structural;
