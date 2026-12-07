// File: rtl/gates/mux32_gate.v
// Description: A 32-bit MUX gate variant module in Verilog. Takes in 2 32-bit inputs
//              and a single-bit sel input, performs bitwise MUX, giving a 32-bit output.
module mux32_gate(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire sel,
    output wire [31:0] out
);
    mux_gate my_mux [31:0] (
        .a(a),
        .b(b),
        .sel(sel),
        .out(out)
    );
endmodule