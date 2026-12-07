# Noralite

**Noralite** (No One Reads Assembly - Lite 🤫) is a 16-bit, Hack-compatible computer system engineered from scratch in synthesizable Verilog — spanning primitive logic gates up to a custom assembler and bytecode compiler.

Built with a strict bottom-up philosophy, the project eliminates high-level black-box abstractions to reconstruct every layer of a general-purpose computing stack:

-  Hardware RTL: Primitive logic gates, ALU, sequential registers, RAM, ROM, and a full 16-bit CPU.

-  Software Toolchain: A custom Hack assembler and a bytecode compiler targeting a subset of the [TBA] language.

## Architecture

Noralite follows a 16-bit computer architecture based on the Hack computer, a minimalistic general purpose computer.

Below is the planned architecture at a glance as a stack:

```
Sorry, I'll bring it up in a bit.
```

## Current Status

- [ ] Create Verilog modules for primitive logic gates (AND, OR, NOT, NAND, NOR, XOR, MUX and DMUX)
- [ ] Create Verilog modules for composite logic gates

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