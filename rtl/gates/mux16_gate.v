// File: rtl/gates/mux16_gate.v
// Description: A 16-bit MUX gate variant module in Verilog. Takes in 2 16-bit inputs
//              and a single-bit sel input, performs bitwise MUX, giving a 16-bit output.
module mux16_gate(
    input wire [15:0] a,
    input wire [15:0] b,
    input wire sel,
    output wire [15:0] out
);
    mux_gate my_mux [15:0] (
        .a(a),
        .b(b),
        .sel(sel),
        .out(out)
    );
endmodule