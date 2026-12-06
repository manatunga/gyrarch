# kestrel-16

_kestrel-16_ is a 16-bit Hack-compatible omputer system built from primitive NAND gates in synthesizable Verilog. 

Essentially, it is an attempt to create and replicate the entire stack that covers from the most fundamental logic gates to a simple working general-purpose computer, with its own simulated CPU, RAM, ROM, an assembler, and a bytecode generator compiled from a subset of the [TBA] language.

The project takes a bottom-up approach: the goal is for minimal usage of existing abstractions and design the entire computer, down to its minute hardware details, from scratch.
