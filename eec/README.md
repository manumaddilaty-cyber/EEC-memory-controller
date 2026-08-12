# ECC Memory Controller

## Overview

This project implements a 64-bit ECC (Error-Correcting Code) Memory Controller using SystemVerilog.

The design uses SEC-DED (Single Error Correction - Double Error Detection) ECC to improve memory reliability.

The controller can:

- Store 64-bit data
- Generate 8 ECC bits
- Store a 72-bit ECC codeword
- Detect single-bit errors
- Correct single-bit errors
- Detect double-bit errors
- Provide error status signals
- Verify the design using a SystemVerilog testbench

---

## Project Features

- 64-bit data
- 8-bit ECC
- 72-bit total memory word
- SEC-DED ECC
- Single-bit error correction
- Double-bit error detection
- Fault injection
- Synthesizable RTL
- SystemVerilog testbench
- Simulation verification

---

## Architecture

```text
             64-bit Data
                  |
                  v
          +---------------+
          | ECC Encoder   |
          +---------------+
                  |
                  | 72-bit Codeword
                  v
          +---------------+
          |    Memory     |
          |   72-bit      |
          +---------------+
                  |
                  | 72-bit Codeword
                  v
          +---------------+
          | ECC Decoder   |
          +---------------+
             |         |
             v         v
        Corrected     Error
          Data        Status