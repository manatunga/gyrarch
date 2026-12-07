# GyrArch

GyrArch is a 16-bit, Hack-compatible computer system engineered from scratch in synthesizable Verilog — spanning primitive logic gates up to a custom assembler and bytecode compiler.

Built with a strict bottom-up philosophy, the project eliminates high-level black-box abstractions to reconstruct every layer of a general-purpose computing stack:

-  Hardware RTL: Primitive logic gates, ALU, sequential registers, RAM, ROM, and a full 16-bit CPU.

-  Software Toolchain: A custom Hack assembler and a bytecode compiler targeting a subset of the [TBA] language.

## Architecture

```
+-----------------------------------------------------------------------+

|                           SOFTWARE TOOLCHAIN                          |
+-----------------------------------------------------------------------+

|  [TBA] Subset Source                                                  |
|         │                                                             |
|         ▼                                                             |
|  Bytecode Compiler   ──►  Generates intermediate stack/VM bytecode    |
|         │                                                             |
|         ▼                                                             |
|  Hack Assembler      ──►  Resolves symbols & emits 16-bit .hack ROM   |
+-----------------------------------------------------------------------+
                                    │
                                    ▼  (16-bit Binary Instructions)
+-----------------------------------------------------------------------+

|                      SYNTHESIZABLE VERILOG RTL                        |
+-----------------------------------------------------------------------+

|  Top-Level Computer  ──►  Hack CPU · ROM32K · RAM16K · Screen / Kbd   |
|         ▲                                                             |
|         │                                                             |
|  Arithmetic & Memory ──►  16-Bit ALU · Adders · DFF · Registers · PC  |
|         ▲                                                             |
|         │                                                             |
|  Primitive Gates     ──►  NAND · NOT · AND · OR · XOR · MUX · DMUX    |
+-----------------------------------------------------------------------+
```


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

(C) 2026 | [MIT License](LICENSE)