# Kestrel-16

_Kestrel-16_ is a 16-bit Hack-compatible computer system built from primitive NAND gates in synthesizable Verilog. 

Essentially, it is an attempt to create and replicate the entire stack that covers from the most fundamental logic gates to a simple working general-purpose computer, with its own simulated CPU, RAM, ROM, an assembler, and a bytecode generator compiled from a subset of the [TBA] language.

The project takes a bottom-up approach: the goal is for minimal usage of existing abstractions and design the entire computer, down to its minute hardware details, from scratch.

## Architecture

TBD

## Repository Structure

```
kestrel-16/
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

TBD