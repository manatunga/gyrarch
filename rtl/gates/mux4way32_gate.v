// File: rtl/gates/mux4way32_gate.v
// Description: A 4-to-1 MUX32 gate variant module in Verilog. Takes in 4 32-bit inputs,
//              a 2-bit sel input, and routes the selected input to a single 32-bit output.
module mux4way32_gate(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [31:0] c,
    input wire [31:0] d,
    input wire [1:0] sel,
    output wire [31:0] out
);
    wire [31:0] top;
    wire [31:0] bottom;

    mux32_gate mux32_1a (
        .a(a),
        .b(b),
        .sel(sel[0]),
        .out(top)
    );

    mux32_gate mux32_1b (
        .a(c),
        .b(d),
        .sel(sel[0]),
        .out(bottom)
    );

    mux32_gate mux32_2 (
        .a(top),
        .b(bottom),
        .sel(sel[1]),
        .out(out)
    );
endmodule