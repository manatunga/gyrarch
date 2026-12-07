// File: rtl/gates/dmux8way_gate.v
// Description: A 1-to-8 DMUX gate variant module in Verilog. Takes in a single-bit input,
//              a 3-bit sel input, and routes it to 8 single-bit outputs accordingly.
module dmux8way_gate(
    input wire in,
    input wire [2:0] sel,
    output wire a,
    output wire b,
    output wire c,
    output wire d,
    output wire e,
    output wire f,
    output wire g,
    output wire h
);
    wire top;
    wire bottom;

    dmux_gate my_dmux (
        .in(in),
        .sel(sel[2]),
        .a(top),
        .b(bottom)
    );

    dmux4way_gate dmux4way_1 (
        .in(top),
        .sel(sel[1:0]),
        .a(a),
        .b(b),
        .c(c),
        .d(d)
    );

    dmux4way_gate dmux4way_2 (
        .in(bottom),
        .sel(sel[1:0]),
        .a(e),
        .b(f),
        .c(g),
        .d(h)
    );
endmodule