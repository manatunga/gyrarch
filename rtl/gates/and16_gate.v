// File: rtl/gates/and16_gate.v
// Description: A 16-bit AND gate variant module in Verilog. Takes in 2 16-bit inputs
//              and performs bitwise AND, giving a 16-bit output.
module and16_gate(
    input wire [15:0] a,
    input wire [15:0] b,
    output wire [15:0] out
);
    and_gate my_and [15:0] (
        .a(a),
        .b(b),
        .out(out)
    );
endmodule