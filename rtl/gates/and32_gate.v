// File: rtl/gates/and32_gate.v
// Description: A 32-bit AND gate variant module in Verilog. Takes in 2 32-bit inputs
//              and performs bitwise AND, giving a 32-bit output.
module and32_gate(
    input wire [31:0] a,
    input wire [31:0] b,
    output wire [31:0] out
);
    and_gate my_and [31:0] (
        .a(a),
        .b(b),
        .out(out)
    );
endmodule