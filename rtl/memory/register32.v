// File: rtl/memory/register32.v
// Description: A 32-bit loadable Register in Verilog. Takes in a
//              single-bit clock signal, a 32-bit input and a single-
//              bit load, and gives out a 32-bit output of either the
//              previous out if load stays low (0) or is overwritten
//              with the new input if load stays high (1).
module register32(
    input wire clk,
    input wire [31:0] in,
    input wire load,
    output wire [31:0] out
);
    bit_reg my_bits [31:0] (
        .clk(clk),
        .in(in),
        .load(load),
        .out(out)
    );
endmodule