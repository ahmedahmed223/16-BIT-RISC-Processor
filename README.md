# ENGIN 341 Final Project: 16-bit RISC Processor

16-bit multicycle RISC processor in VHDL (lecture MIPS datapath with 4 muxes, SM chart S0-S5),
running on the original Zybo (xc7z010clg400-1) with Vivado 2025.2.

## Folders

| Folder | What's in it |
|---|---|
| `src/` | CPU: `alu`, `regfile`, `prog_mem`, `data_mem`, `pc_unit`, `decoder`, `control_fsm`, `cpu_top` |
| `src/board/` | Zybo wrapper + reused Lab 3 / Lab 4 modules (button conditioner, dividers, 7 seg driver) |
| `sim/` | `tb_pkg` (to_hex function, check / check_mem procedures) and one self checking testbench per module, plus Program 1, Program 2 and Program 3 |
| `constrs/` | Zybo pin constraints |
| `scripts/` | `create_project.tcl` rebuilds the Vivado project in `vivado/` |

## Build the project

In the Vivado 2025.2 Tcl console, `cd` into this folder and run:

```
source scripts/create_project.tcl
```

Simulation: right click a testbench in Simulation Sources, Set as Top, Run Behavioral Simulation.
Every testbench runs to the end on its own and prints `pass` / `FAIL` lines and a `PASSED` line.

| Testbench | Expected |
|---|---|
| `tb_program1` | memory 5, 12, 17, 13, 4, 9, 16, 7, 88 clock cycles |
| `tb_program2` | 8; 0, 1, 1, 2, 3, 5, 8, 13; 143, 359 clock cycles |
| `tb_program3` | bubble sort, memory 1, 3, 5, 7, 9, 14, 703 clock cycles |
| `tb_xor` | 6, 0xFFF3, 12, 38 clock cycles |
| `tb_bne` | 15, 3, 7, 73 clock cycles |
| `tb_ori` | 15, 5, 0xFFFC, 12, 38 clock cycles |
| `tb_sra` | 0xFFFC, 0x7FFC, 6, 0xFFFF, 46 clock cycles |

## Extension instructions

| Instruction | Format | Encoding | Test program (`Prog_Sel`) |
|---|---|---|---|
| xor rd, rs, rt | R | `0000 rs rt rd 101` | `010` |
| bne rs, rt, imm | I | `0111 rs rt imm` (taken when rs /= rt) | `011` |
| ori rt, rs, imm | I | `1000 rs rt imm` (imm sign extended) | `100` |
| sra rd, rs | R | `0001 rs 000 rd 010` (sign bit copied in) | `101` |

`Prog_Sel` is 3 bits: `000` Program 1, `001` Program 2, `010`-`101` the extension tests, `110` Program 3 (bubble sort).
The Zybo button steps through Program 1, Program 2 and Program 3.

## Zybo controls

| Control | Does |
|---|---|
| BTN0 | reset |
| BTN1 | step, one press = one CPU clock |
| BTN2 | viewer page (words 0-7 / 8-15), LED1 on = page 2 |
| BTN3 | program select (Program 1 -> 2 -> 3 -> 1), LED2 off = Program 1, on = Program 2, blinking = Program 3, press reset after |
| SW3 | 0 = step mode, 1 = run mode (4 Hz) |
| SW2-SW0 | memory viewer word, address = word x 2 |
| 7 seg Pmod (top row of JC + JD, same as Lab 3) | step mode: the PC (hex). run mode: low byte of the selected word (hex) |
| LED0 | HALT |
| LED3 | flips every CPU clock |

## Board demo

1. Generate Bitstream, open Hardware Manager, Program Device.
2. Program 1: LED2 off, press BTN0, SW3 off, press BTN1 a few times (LED3 flips each press,
   the display shows the PC: 00, 02 after the first press, 04 after the fifth).
3. Flip SW3 on, wait for LED0 (about 22 s at 4 Hz).
4. Step SW2-SW0 through 0-7: display shows 05, 0C, 11, 0D, 04, 09, 10, 07.
5. Program 2: press BTN3 (LED2 on), press BTN0. With SW3 off, step through a loop: the PC
   counts up to 1E (the jmp), shows 20 after its fetch (PC + 2), then 0E after S1
   (PC + 2 + offset x 2 = 20 - 18), which shows the loop working.
   Then SW3 on, wait for LED0 (about 90 s).
6. Words 0-7 show 08, 00, 01, 01, 02, 03, 05, 08. Press BTN2 (LED1 on): word 8 = 0D, word 9 = 8F (143).
7. Program 3: press BTN2 (LED1 off), press BTN3 (LED2 blinking), press BTN0, SW3 on, wait for LED0
   (about 3 min). Words 0-5 show 01, 03, 05, 07, 09, 0E.
