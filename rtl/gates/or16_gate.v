// File: rtl/gates/or16_gate.v
// Description: A 16-bit OR gate variant module in Verilog. Takes in 2 16-bit inputs
//              and performs bitwise OR, giving a 16-bit output.
module or16_gate(
    input wire [15:0] a,
    input wire [15:0] b,
    output wire [15:0] out
);
    or_gate my_or [15:0] (
        .a(a),
        .b(b),
        .out(out)
    );
endmodule