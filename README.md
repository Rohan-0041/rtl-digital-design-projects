# 5-Stage Pipelined MIPS32 Processor | Verilog

## Overview
A 5-stage pipelined MIPS32 processor implemented in Verilog. Models the classic IF → ID → EX → MEM → WB pipeline with two-phase clocking, branch handling, and a HLT instruction for clean termination.

## Pipeline Stages

| Stage | Clock | Description |
|-------|-------|-------------|
| IF — Instruction Fetch | clk1 | Fetches instruction from memory, updates PC |
| ID — Instruction Decode | clk2 | Decodes instruction, reads registers, sign-extends immediate |
| EX — Execute | clk1 | ALU operations, branch target calculation |
| MEM — Memory Access | clk2 | Load/store to data memory |
| WB — Write Back | clk1 | Writes result back to register file |

## Supported Instructions

| Type | Instructions |
|------|-------------|
| R-type ALU | ADD, SUB, AND, OR, SLT, MUL |
| I-type ALU | ADDI, SUBI, SLTI |
| Memory | LW, SW |
| Branch | BEQZ, BNEQZ |
| Control | HLT |

## Architecture

- **Register file:** 32 × 32-bit general purpose registers
- **Memory:** 1024 × 32-bit unified memory
- **Clocking:** Two-phase (clk1/clk2) to avoid pipeline register conflicts
- **Branch handling:** Resolved at EX stage; TAKEN_BRANCH flag prevents spurious stores

## Pipeline Registers

```
IF/ID  → IF_ID_IR, IF_ID_NPC
ID/EX  → ID_EX_IR, ID_EX_NPC, ID_EX_A, ID_EX_B, ID_EX_Imm, ID_EX_type
EX/MEM → EX_MEM_IR, EX_MEM_ALUOut, EX_MEM_B, EX_MEM_cond, EX_MEM_type
MEM/WB → MEM_WB_IR, MEM_WB_ALUOut, MEM_WB_LMD, MEM_WB_type
```

## Files

| File | Description |
|------|-------------|
| `qs_mips.sv` | RTL design — full 5-stage pipeline |
| `qs_mips_tb.sv` | Testbench with preloaded instruction memory |

## Simulation
Tested on EDA Playground. Testbench preloads a program into memory and verifies execution through the pipeline stages.
