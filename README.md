# RISV32I – Single-Cycle RV32I Processor on Basys3 (Verilog)

A small single-cycle 32-bit RISC-V (RV32I subset) processor written in Verilog and targeted at the **Digilent Basys3** (Xilinx Artix-7 XC7A35T) FPGA board.

The built-in demo program reads a number **n** from the board switches, computes the sum **1 + 2 + ... + n**, and shows the result on the LEDs (binary) and the 7-segment display (decimal).

---

## Features

- Single-cycle RISC-V core (RV32I subset)
- Memory-mapped I/O: switches as input, LEDs as output
- 25 MHz CPU clock derived from the 100 MHz board clock
- 4-digit decimal 7-segment display with leading-zero blanking
- Input synchronisers for the switches and reset
- Self-checking-style testbench that prints the computed sums

---

## Supported Instructions

| Type      | Instructions                      |
|-----------|-----------------------------------|
| R-type    | `add`, `sub`, `and`, `or`         |
| I-type    | `addi`, `andi`, `ori`, `lw`       |
| S-type    | `sw`                              |
| B-type    | `beq`, `bne`                      |
| U-type    | `lui`                             |

---

## Repository Structure

| File                  | Description                                                        |
|-----------------------|--------------------------------------------------------------------|
| `riscv_top_final.v`   | Top-level module: clock divider, synchronisers, core, memories, display |
| `riscv_core.v`        | Processor core (PC, register file, ALU, control, branch logic)     |
| `control_unit.v`      | Instruction decoder / control signal generation                    |
| `alu.v`               | ALU: ADD, SUB, AND, OR + zero flag                                 |
| `imm_gen.v`           | Immediate generator (I, S, B, U formats)                           |
| `reg_file.v`          | 32 x 32-bit register file (x0 hard-wired to zero)                  |
| `instr_mem.v`         | Instruction memory with the demo program hard-coded                |
| `data_mem.v`          | 64-word data RAM + memory-mapped I/O                               |
| `clk_divider.v`       | Clock divider (100 MHz -> 25 MHz)                                  |
| `seven_seg.v`         | Binary-to-decimal 7-segment driver (multiplexed)                   |
| `tb_riscv _final.v`   | Testbench                                                          |
| `basys3_final.xdc`    | Basys3 pin constraints                                             |

---

## Memory Map

| Address            | Access | Function                                   |
|--------------------|--------|--------------------------------------------|
| `0x0000 - 0x00FF`  | R/W    | Data RAM (64 words)                        |
| `0x1000`           | R      | Switch input `n` (lower 8 bits)            |
| `0x1004`           | W      | LED output (lower 16 bits)                 |

Address bit 12 selects I/O instead of RAM.

---

## Demo Program

Stored in `instr_mem.v`. It loops forever: read `n`, add `n + (n-1) + ... + 1`, write the sum to the LEDs.

```
0x00  lui  x5, 1          # x5 = 0x1000 (I/O base)
0x04  lw   x10, 0(x5)     # x10 = n (switches)
0x08  addi x11, x0, 0     # sum = 0
0x0C  beq  x10, x0, +16   # if n == 0, skip loop
0x10  add  x11, x11, x10  # sum += n
0x14  addi x10, x10, -1   # n--
0x18  bne  x10, x0, -8    # loop while n != 0
0x1C  sw   x11, 4(x5)     # LEDs = sum
0x20  beq  x0, x0, -28    # jump back to 0x04
```

---

## Board Usage (Basys3)

| Basys3 Resource   | Function                                   |
|-------------------|--------------------------------------------|
| `SW0`             | Reset (1 = reset, 0 = run)                 |
| `SW1 - SW8`       | Input `n` (8-bit, `SW1` = LSB)             |
| `LED0 - LED15`    | Sum in binary                              |
| 7-segment display | Sum in decimal (0 - 9999)                  |

- If the sum is larger than 9999, the display shows `----`; the LEDs still show the exact binary value.
- Maximum sum for `n = 255` is `32640`.

### Steps

1. Set `SW0` high (reset), set your value of `n` on `SW1 - SW8`.
2. Set `SW0` low to run.
3. Read the result on the LEDs and the 7-segment display.

---

## Building with Vivado

1. Create a new RTL project targeting **XC7A35T-1CPG236C** (Basys3).
2. Add all `.v` files as design sources (except the testbench, which goes in simulation sources).
3. Add `basys3_final.xdc` as the constraints file.
4. Set `riscv_top` as the top module.
5. Run Synthesis -> Implementation -> Generate Bitstream.
6. Open Hardware Manager and program the board.

---

## Simulation

### Vivado

Add `tb_riscv _final.v` as a simulation source, set `tb_riscv` as the simulation top, and run the behavioural simulation.

### Icarus Verilog (Ubuntu 22.04)

```bash
sudo apt update
sudo apt install iverilog gtkwave
```

The top module instantiates the Xilinx `BUFG` primitive, which Icarus does not know. Create a tiny stub file `bufg_stub.v` (simulation only, do not add it to Vivado):

```verilog
module BUFG(input I, output O);
    assign O = I;
endmodule
```

Then compile and run (the testbench filename contains a space, so keep the quotes):

```bash
iverilog -o sim alu.v clk_divider.v control_unit.v data_mem.v imm_gen.v \
         instr_mem.v reg_file.v riscv_core.v riscv_top_final.v seven_seg.v \
         bufg_stub.v "tb_riscv _final.v"
vvp sim
```

### Expected results

```
n=10   sum=55    (expected 55)
n=100  sum=5050  (expected 5050)
n=0    sum=0     (expected 0)
n=255  sum=32640 Edit file￼
RISV32I – Single-Cycle RV32I Processor on Basys3 (Verilog)
A small single-cycle 32-bit RISC-V (RV32I subset) processor written in Verilog and targeted at the Digilent Basys3 (Xilinx Artix-7 XC7A35T) FPGA board.

The built-in demo program reads a number n from the board switches, computes the sum 1 + 2 + ... + n, and shows the result on the LEDs (binary) and the 7-segment display (decimal).

Features
Single-cycle RISC-V core (RV32I subset)
Memory-mapped I/O: switches as input, LEDs as output
25 MHz CPU clock derived from the 100 MHz board clock
4-digit decimal 7-segment display with leading-zero blanking
Input synchronisers for the switches and reset
Self-checking-style testbench that prints the computed sums
Supported Instructions
Type	Instructions
R-type	add, sub, and, or
I-type	addi, andi, ori, lw
S-type	sw
B-type	beq, bne
U-type	lui
Repository Structure
File	Description
riscv_top_final.v	Top-level module: clock divider, synchronisers, core, memories, display
riscv_core.v	Processor core (PC, register file, ALU, control, branch logic)
control_unit.v	Instruction decoder / control signal generation
alu.v	ALU: ADD, SUB, AND, OR + zero flag
imm_gen.v	Immediate generator (I, S, B, U formats)
reg_file.v	32 x 32-bit register file (x0 hard-wired to zero)
instr_mem.v	Instruction memory with the demo program hard-coded
data_mem.v	64-word data RAM + memory-mapped I/O
clk_divider.v	Clock divider (100 MHz -> 25 MHz)
seven_seg.v	Binary-to-decimal 7-segment driver (multiplexed)
tb_riscv _final.v	Testbench
basys3_final.xdc	Basys3 pin constraints
Memory Map
Address	Access	Function
0x0000 - 0x00FF	R/W	Data RAM (64 words)
0x1000	R	Switch input n (lower 8 bits)
0x1004	W	LED output (lower 16 bits)
Address bit 12 selects I/O instead of RAM.

Demo Program
Stored in instr_mem.v. It loops forever: read n, add n + (n-1) + ... + 1, write the sum to the LEDs.

0x00  lui  x5, 1          # x5 = 0x1000 (I/O base)
0x04  lw   x10, 0(x5)     # x10 = n (switches)
0x08  addi x11, x0, 0     # sum = 0
0x0C  beq  x10, x0, +16   # if n == 0, skip loop
0x10  add  x11, x11, x10  # sum += n
0x14  addi x10, x10, -1   # n--
0x18  bne  x10, x0, -8    # loop while n != 0
0x1C  sw   x11, 4(x5)     # LEDs = sum
0x20  beq  x0, x0, -28    # jump back to 0x04
￼
Board Usage (Basys3)
Basys3 Resource	Function
SW0	Reset (1 = reset, 0 = run)
SW1 - SW8	Input n (8-bit, SW1 = LSB)
LED0 - LED15	Sum in binary
7-segment display	Sum in decimal (0 - 9999)
If the sum is larger than 9999, the display shows ----; the LEDs still show the exact binary value.
Maximum sum for n = 255 is 32640.
Steps
Set SW0 high (reset), set your value of n on SW1 - SW8.
Set SW0 low to run.
Read the result on the LEDs and the 7-segment display.

---

## Design Notes

- **Clock:** `clk_divider` produces 25 MHz from the 100 MHz input and feeds it through a `BUFG`.
- **Synchronisers:** the switches and reset pass through a 2-flip-flop chain before reaching the core.
- **Control flow:** `beq` and `bne` are distinguished by `funct3[0]`; the branch target is `PC + imm`.
- **Register x0:** reads always return 0 and writes are ignored.
- **Display:** a free-running counter multiplexes the four digits at roughly 760 Hz refresh.

---

## Limitations

- Only a subset of RV32I is implemented (no `jal`, `jalr`, `slt`, shifts, XOR, `auipc`, byte/halfword loads and stores).
- The ALU has no shift or compare operations.
- Instruction memory is a hard-coded ROM;
