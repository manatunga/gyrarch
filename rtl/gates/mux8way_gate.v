// File: rtl/gates/mux8way_gate.v
// Description: A 8-to-1 MUX gate variant module in Verilog. Takes in 8 single-bit inputs,
//              a 3-bit sel input, and routes the selected input to a single 1-bit output.
module mux8way_gate(
    input wire a,
    input wire b,
    input wire c,
    input wire d,
    input wire e,
    input wire f,
    input wire g,
    input wire h,
    input wire [2:0] sel,
    output wire out
);
    wire top;
    wire bottom;

    mux4way_gate mux4_1a (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel[1:0]),
        .out(top)
    );

    mux4way_gate mux4_1b (
        .a(e),
        .b(f),
        .c(g),
        .d(h),
        .sel(sel[1:0]),
        .out(bottom)
    );

    mux_gate my_mux (
        .a(top),
        .b(bottom),
        .sel(sel[2]),
        .out(out)
    );
endmodule