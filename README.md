# Noralite

> Current Status: Phase 1 — Gate Construction | Language: Verilog | Licensed Under: MIT License

**Noralite** (_No One Reads Assembly - Lite_ 🤫) is a 16-bit, Hack-compatible computer system engineered from scratch in synthesizable Verilog — spanning primitive logic gates up to a custom assembler and bytecode compiler.

Built with a strict bottom-up philosophy, the project eliminates high-level black-box abstractions to reconstruct every layer of a general-purpose computing stack:

-  Hardware RTL: Primitive logic gates, ALU, sequential registers, RAM, ROM, and a full 16-bit CPU.

-  Software Toolchain: A custom Hack assembler and a bytecode compiler targeting a subset of the [TBA] language.

## Architecture

Noralite follows a 16-bit computer architecture based on the Hack computer, a minimalistic general purpose full-stack computer system.

Below is the planned architecture at a glance as a stack:

```
        +=======================================================================+
        |                                                                       |
        |                        SOFTWARE TOOLCHAIN (src/)                      |
        |                                                                       |
        |   [ [TBA] Source Code ]                                               |
        |            |                                                          |
        |            v                                                          |
        |   [ Bytecode Compiler ]  --->  ( VM / Intermediate Code )             |
        |            |                                                          |
        |            v                                                          |
        |   [  NORA Assembler   ]  --->  ( 16-bit Machine Code / .nora )        |
        +==================================+====================================+
                                           | loads into ROM
                                           v
        +=======================================================================+
        |                                                                       |
        |                    NORALITE COMPUTER SYSTEM (rtl/core/)               |
        |                                                                       |
        |   +-----------------------+               +-----------------------+   |
        |   |       ROM (32K)       |               |       MEMORY MAP      |   |
        |   | (Instruction Memory)  |               |  - RAM16K (Data)      |   |
        |   +-----------+-----------+               |  - Screen I/O (8K)    |   |
        |               | instruction[15:0]         |  - Keyboard I/O (1)   |   |
        |               |                           +---+---------------+---+   |
        |               |                               |               ^       |
        |               |                     inM[15:0] |   outM[15:0]  |       |
        |               v                               v   addressM    |       |
        |   +-----------------------------------------------------------+---+   |
        |   |                           16-BIT CPU                          |   |
        |   |                                                               |   |
        |   |   +---------------+   +-------------------+   +-----------+   |   |
        |   |   |    Control    |   |     Registers     |   |    ALU    |   |   |
        |   |   |   & Decoder   |   |   [ A ]   [ D ]   |   |  (16-bit) |   |   |
        |   |   +---------------+   |   [      PC     ] |   +-----------+   |   |
        |   |                       +-------------------+                   |   |
        |   +---------------------------------------------------------------+   |
        +==================================^====================================+
                                           | built from
        +==================================+====================================+
        |                                                                       |
        |                     HARDWARE BUILDING BLOCKS (rtl/)                   |
        |                                                                       |
        |   [ memory/ ] : DFF -> Bit -> Register -> RAM8..RAM16K, PC            |
        |   [ alu/    ] : HalfAdder -> FullAdder -> Add16, Inc16 -> Hack ALU    |
        |   [ gates/  ] : NAND, NOT, AND, OR, XOR, MUX, DMUX (+ 16-bit/Multi)   |
        +=======================================================================+
```

## Current Status

- [x] Create Verilog modules for primitive logic gates (And, Or, Not, Nand, Nor, Xor, Mux and DMux)
- [x] Create Verilog modules for 16-bit buses (And16, Or16, Not16 and Mux16)
- [ ] Create Verilog modules for multi-way variants (Or8Way, Mux4Way16, Mux8Way16, DMux4Way, DMux8Way)

## Repository Structure

```
noralite/
├── rtl/                  # Synthesizable Verilog hardware
│   ├── gates/            # Primitive & multi-bit logic gates
│   ├── alu/              # Adders and 16-bit Hack ALU
│   ├── memory/           # Registers, RAM blocks, and Program Counter
│   └── core/             # CPU, Memory map, ROM, and top-level Computer
├── tb/                   # Verilog testbenches mirroring rtl/
│   ├── gates/
│   ├── alu/
│   ├── memory/
│   └── core/
├── src/                  # Software toolchain & OS
├── programs/             # Assembly tests & software applications
├── Makefile              # End-to-end pipeline
└── README.md             # Full-stack architecture diagram & build pipeline
```

## License

(C) 2026 | Licensed under the [MIT License](LICENSE).