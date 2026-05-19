# RISC-V RV32I Single-Cycle Processor

![Simulation](waveform.png)

## Overview
A fully functional RISC-V RV32I single-cycle processor implemented from scratch in Verilog HDL. Implements all 37 base integer instructions across 6 encoding formats (R/I/S/B/U/J), verified using a self-checking testbench with 20 automated assertions — all passing in Xilinx Vivado.

## Features
- All 37 RV32I base integer instructions implemented
- 7 RTL modules: ALU, Control Unit, Register File, Immediate Generator, Branch Unit, Instruction ROM, Data RAM
- Byte-addressable data memory with sign-extended loads (LB/LH/LW/LBU/LHU)
- All 6 branch conditions: BEQ, BNE, BLT, BGE, BLTU, BGEU
- JAL and JALR jump instructions with link register support
- Self-checking testbench — 20/20 assertions pass

## File Structure
├── alu.v             → Arithmetic Logic Unit (11 operations)
├── control_unit.v    → Decodes opcode into 10 control signals
├── reg_file.v        → 32 × 32-bit register file (x0 hardwired to 0)
├── imm_gen.v         → Sign-extends immediates for all 5 formats
├── branch_unit.v     → Evaluates all 6 branch conditions
├── instr_mem.v       → 256-word instruction ROM
├── data_mem.v        → 1KB byte-addressable data RAM
├── riscv_cpu.v       → Top-level: connects all modules
├── tb_riscv_cpu.v    → Self-checking testbench (20 assertions)
└── program.hex       → Test program machine code

## Simulation Results
RESULTS: 20 PASSED  |  0 FAILED
*** ALL TESTS PASSED - PROCESSOR OK! ***

| Register | Expected | Instruction |
|----------|----------|-------------|
| x1 | 5 | ADDI x1, x0, 5 |
| x3 | 15 | ADD x3 = x1 + x2 |
| x8 | 1 | SLT x8 = (5 < 10) |
| x15 | 15 | LW x15 = mem[100] |
| x16 | 42 | BEQ branch taken |
| x19 | 55 | JAL destination |

## Tools Used
| Tool | Purpose |
|------|---------|
| Xilinx Vivado 2022 | Simulation, waveform analysis |
| Verilog HDL | RTL design language |
| Python | Assembler script (gen_hex.py) |

## How to Run
1. Clone this repository
2. Open Xilinx Vivado → Create New Project
3. Add all `.v` files as Design Sources
4. Add `tb_riscv_cpu.v` as Simulation Source
5. Set absolute path of `program.hex` in `instr_mem.v`
6. Click Run Simulation → Run Behavioral Simulation
7. Check TCL Console for `20 PASSED | 0 FAILED`

## Waveform Signals to Verify
| Signal | Expected Behaviour |
|--------|--------------------|
| `clk` | Regular square wave |
| `pc_out` | Increments by 4 every cycle |
| `alu_result_out` | Matches expected result per instruction |
| `mem_write_out` | HIGH only at SW instruction |
| `mem_read_out` | HIGH only at LW instruction |

## Future Extensions
- 5-stage pipeline with hazard detection and forwarding
- Direct-mapped L1 instruction cache
- RV32M extension (multiply/divide)
- UART debug interface
