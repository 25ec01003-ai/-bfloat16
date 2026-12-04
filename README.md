# -bfloat16
DEC project 1

# BFloat16 Floating-Point Adder/Subtractor using Verilog

## Project Overview
This project implements a **16-bit BFloat16 Floating-Point Adder and Subtractor** using Verilog HDL.

The design performs addition and subtraction of two BFloat16 numbers and displays the 16-bit result through LEDs using a top-level module.

## Features
- 16-bit BFloat16 floating-point representation.
- Addition and subtraction operations.
- Automatic exponent alignment.
- Mantissa addition and subtraction.
- Result normalization.
- Handling of special cases:
  - Zero
  - Infinity
  - Not a Number (NaN)
- Synchronous input loading with asynchronous reset.

## BFloat16 Format

BFloat16 consists of 16 bits:

| Field | Number of bits |
|---|---:|
| Sign | 1 |
| Exponent | 8 |
| Fraction (Mantissa) | 7 |
| **Total** | **16** |

## Project Structure

```text
BFloat16-Adder-Subtractor/
│
├── bfloat16.v
│   └── Main BFloat16 arithmetic unit
│
├── top_bfloat16.v
│   └── Top-level module for FPGA interfacing
│
└── README.md
```

## Module Description

### 1. bfloat16.v
The main arithmetic module.

**Inputs:**
- `a[15:0]` – First BFloat16 operand.
- `b[15:0]` – Second BFloat16 operand.
- `op` – Operation selector:
  - `0` – Addition
  - `1` – Subtraction

**Output:**
- `result[15:0]` – 16-bit arithmetic result.

### 2. top_bfloat16.v
The top-level module connects the arithmetic unit to FPGA inputs and outputs.

**Inputs:**
- `clk` – Clock signal.
- `rst` – Reset signal.
- `sw[15:0]` – Switch inputs.

**Output:**
- `led[15:0]` – Displays the arithmetic result.

### Switch Configuration

| Switches | Operation |
|---|---|
| `sw[15:14] = 00` | Load operand A |
| `sw[15:14] = 01` | Load operand B |
| `sw[15:14] = 10` | Select operation using `sw[0]` |
| `sw[15:14] = 11` | Hold previous values |

## Working Principle

1. Extract the sign, exponent and mantissa fields from both operands.
2. Compare exponents and align mantissas.
3. Determine whether to add or subtract based on operand signs and operation selection.
4. Perform mantissa arithmetic.
5. Normalize the result and adjust the exponent.
6. Handle special cases such as zero, infinity and NaN.
7. Generate the final 16-bit BFloat16 result.

## Tools Required
- Verilog HDL
- Xilinx Vivado Design Suite (for FPGA implementation)
- FPGA development board (if implementing the top-level module physically)

## How to Run
1. Create a new RTL project in Vivado.
2. Add `bfloat16.v` and `top_bfloat16.v` as design sources.
3. Set `top_bfloat16` as the top module.
4. Add the appropriate XDC constraints for your FPGA board.
5. Run synthesis and implementation.
6. Generate the bitstream and program the FPGA.

## Applications
- Floating-point arithmetic hardware.
- Digital system design.
- Computer architecture.
- Hardware accelerators and arithmetic units.

## Author
Developed as a Verilog HDL digital design project.
