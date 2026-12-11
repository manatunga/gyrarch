// File: rtl/gates/mux8way32_gate.v
// Description: A 4-to-1 MUX gate variant module in Verilog. Takes in 4 single-bit inputs,
//              a 2-bit sel input, and routes the selected input to a single 1-bit output.
module mux4way_gate(
    input wire a,
    input wire b,
    input wire c,
    input wire d,
    input wire [1:0] sel,
    output wire out
);
    wire top;
    wire bottom;

    mux_gate mux_1a (
        .a(a),
        .b(b),
        .sel(sel[0]),
        .out(top)
    );

    mux_gate mux_1b (
        .a(c),
        .b(d),
        .sel(sel[0]),
        .out(bottom)
    );

    mux_gate mux_2 (
        .a(top),
        .b(bottom),
        .sel(sel[1]),
        .out(out)
    );
endmodule