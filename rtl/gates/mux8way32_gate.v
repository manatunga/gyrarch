// File: rtl/gates/mux8way32_gate.v
// Description: A 8-to-1 MUX32 gate variant module in Verilog. Takes in 8 32-bit inputs,
//              a 3-bit sel input, and routes the selected input to a single 32-bit output.
module mux8way32_gate(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [31:0] c,
    input wire [31:0] d,
    input wire [31:0] e,
    input wire [31:0] f,
    input wire [31:0] g,
    input wire [31:0] h,
    input wire [2:0] sel,
    output wire [31:0] out
);
    wire [31:0] top;
    wire [31:0] bottom;

    mux4way32_gate mux4way32_1 (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel[1:0]),
        .out(top)
    );

    mux4way32_gate mux4way32_2 (
        .a(e),
        .b(f),
        .c(g),
        .d(h),
        .sel(sel[1:0]),
        .out(bottom)
    );

    mux32_gate my_mux32 (
        .a(top),
        .b(bottom),
        .sel(sel[2]),
        .out(out)
    );
endmodule