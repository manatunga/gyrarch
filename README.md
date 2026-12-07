# Noralite

> Current Status: Phase 1 — Gate Construction [`COMPLETE`] (`NEXT`: Phase 2 — ALU) | Language: Verilog | Licensed Under: MIT License

Noralite (_No One Reads Assembly_ Lite - *ahem* ) is a 32-bit, Hack-inspired computer system engineered from scratch in synthesizable Verilog — spanning primitive logic gates up to a custom assembler and compiler.

Built with a strict bottom-up philosophy, the project eliminates high-level black-box abstractions to reconstruct every layer of a general-purpose computing stack:

-  Hardware RTL: Primitive logic gates, 32-bit ALU, sequential registers, RAM, ROM, and a full 32-bit CPU.
-  Software Toolchain: A custom assembler and a compiler targeting a subset of the C language.

## Architecture

Noralite follows a 32-bit computer architecture inspired by the Hack computer, a minimalistic general-purpose full-stack computer system.

Below is the planned architecture at a glance as a stack:

```
Under construction...
```

## Current Status

### Phase 1

- [x] Create Verilog modules for primitive logic gates (And, Or, Not, Nand, Nor, Xor, Mux, and DMux)
- [x] Create Verilog modules for 32-bit buses (And32, Or32, Not32, Xor32, and Mux32)
- [x] Create Verilog modules for multi-way variants (Or32Way, Mux4Way32, Mux8Way32, DMux4Way, and DMux8Way)

### Phase 2

- [ ] Build 32-bit arithmetic circuits and ALU (HalfAdder, FullAdder, Add32, Inc32, and ALU32)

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