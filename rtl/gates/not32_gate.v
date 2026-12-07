// File: rtl/gates/not32_gate.v
// Description: A 32-bit NOT variant gate module in Verilog. Takes in a 32-bit input
//              and performs bitwise NOT, giving a 32-bit output.
module not32_gate(
    input wire [31:0] in,
    output wire [31:0] out
);
    not_gate my_not [31:0] (
        .in(in),
        .out(out)
    );
endmodule