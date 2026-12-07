// File: rtl/gates/or32_gate.v
// Description: A 32-bit OR gate variant module in Verilog. Takes in 2 32-bit inputs
//              and performs bitwise OR, giving a 32-bit output.
module or32_gate(
    input wire [31:0] a,
    input wire [31:0] b,
    output wire [31:0] out
);
    or_gate my_or [31:0] (
        .a(a),
        .b(b),
        .out(out)
    );
endmodule