# NORAlite

> Current Status: Phase 3 - Memory | Language: Verilog, C/C++ | Licensed Under: MIT License

**NORAlite*** is a 32-bit (RV32I) computer system based on the RISC-V architecture, engineered from scratch in synthesizable Verilog — spanning primitive logic gates up to a custom assembler, operating system, and compiler.

Built with a strict bottom-up philosophy, the project eliminates high-level black-box abstractions to reconstruct every layer of a general-purpose computing stack:

- Hardware RTL: Primitive logic gates, 32-bit ALU, sequential registers, RAM, ROM, and a full 32-bit CPU.
- Software Toolchain: A custom assembler and a compiler targeting either a subset of C or a custom language (under consideration).

*\*Fun fact: NORA stands for "No One Reads Assembly".*

## Architecture

NORAlite implements a minimalistic, general-purpose full-stack computer system based on the RISC-V RV32I instruction set.

Below is the planned architecture at a glance as a stack:

```
Under construction...
```

## Current Status

### Phase 1 - Logic Gates Foundation

- [x] Create Verilog modules for primitive logic gates (And, Or, Not, Nand, Nor, Xor, Mux, and DMux)
- [x] Create Verilog modules for 32-bit buses (And32, Or32, Not32, Xor32, and Mux32)
- [x] Create Verilog modules for multi-way variants (Or32Way, Mux4Way32, Mux8Way32, DMux4Way, and DMux8Way)

### Phase 2 - Arithmetic Logic Unit

- [x] Build 32-bit arithmetic circuits for ALU32 (HalfAdder, FullAdder, Add32, Inc32, BarrelShifter32)
- [X] Build the 32-bit RV32I Arithmatic Logic Unit (ALU32)

### Phase 3 - Sequential Logic, Memory and Counter

- [x] Construct DFF, a 1-bit and 32-bit loadable registers
- [x] Construct the 32 general-purpose 32-bit registers (Register File)
- [ ] Construct the Program Counter (PC)
- [ ] Construct the memory modules (Instruction Memory and Data Memory)

## Repository Structure

```
noralite/
├── rtl/                  # Synthesizable Verilog hardware
│   ├── gates/            # Primitive & multi-bit logic gates
│   ├── alu/              # Adders and 32-bit ALU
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