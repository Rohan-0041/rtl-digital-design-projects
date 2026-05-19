# Parameterized FIFO | SystemVerilog

## Overview
A fully parameterized synchronous FIFO (First-In First-Out) buffer implemented in SystemVerilog. Configurable data width and depth, designed with synthesizable RTL in mind.

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `DATA_W` | 8 | Width of each data entry (bits) |
| `DEPTH` | 4 | Number of entries the FIFO can hold |

## Interface

| Signal | Direction | Description |
|--------|-----------|-------------|
| `clk` | Input | Clock |
| `reset` | Input | Active-high synchronous reset |
| `push_i` | Input | Push enable |
| `push_data_i` | Input | Data to write |
| `pop_i` | Input | Pop enable |
| `pop_data_o` | Output | Data read out |
| `full_o` | Output | FIFO full flag |
| `empty_o` | Output | FIFO empty flag |

## Key Design Decisions

- **Wrapped pointer technique** — A single-bit wrap flag toggles every time a pointer wraps around. This allows reliable full/empty distinction when `rd_ptr == wr_ptr`, which would otherwise be ambiguous.
- **Simultaneous push/pop (ST_BOTH)** — Both read and write pointers are updated in the same cycle without data corruption.
- **RTL partitioning** — Combinational logic in `always_comb`, sequential state in `always_ff`. Clean separation for synthesis and readability.

## Full / Empty Detection

```
empty = (rd_ptr == wr_ptr) && (wrapped_rd == wrapped_wr)
full  = (rd_ptr == wr_ptr) && (wrapped_rd != wrapped_wr)
```

## Files

| File | Description |
|------|-------------|
| `qs_fifo.sv` | RTL design |
| `qs_fifo_tb.sv` | Directed testbench with VCD dump |

## Simulation
Tested on EDA Playground. Testbench covers:
- Reset behaviour
- Sequential push operations
- Pop sequence
- Idle cycles

## Instantiation Example
```systemverilog
qs_fifo #(
  .DATA_W(16),
  .DEPTH(8)
) u_fifo (
  .clk(clk),
  .reset(reset),
  .push_i(push),
  .push_data_i(data_in),
  .pop_i(pop),
  .pop_data_o(data_out),
  .full_o(full),
  .empty_o(empty)
);
```
