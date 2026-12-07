// File: rtl/gates/dmux4way_gate.v
// Description: A 1-to-4 DMUX gate variant module in Verilog. Takes in a single-bit input,
//              a 2-bit sel input, and routes it to 4 single-bit outputs accordingly.
module dmux4way_gate(
    input wire in,
    input wire [1:0] sel,
    output wire a,
    output wire b,
    output wire c,
    output wire d
);
    wire top;
    wire bottom;

    dmux_gate dmux1 (
        .in(in),
        .sel(sel[1]),
        .a(top),
        .b(bottom)
    );

    dmux_gate dmux2a (
        .in(top),
        .sel(sel[0]),
        .a(a),
        .b(b)
    );

    dmux_gate dmux2b (
        .in(bottom),
        .sel(sel[0]),
        .a(c),
        .b(d)
    );
endmodule