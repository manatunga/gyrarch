// File: rtl/gates/xor32.v
// Description: A 32-bit XOR gate variant module in Verilog. Takes in 2 32-bit inputs
//              and performs bitwise XOR, giving a 32-bit output.
module xor32_gate(
    input wire [31:0] a,
    input wire [31:0] b,
    output wire [31:0] out
);
    xor_gate my_xor [31:0] (
        .a(a),
        .b(b),
        .out(out)
    );
endmodule