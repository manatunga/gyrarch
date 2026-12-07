// File: rtl/gates/not16_gate.v
// Description: A 16-bit NOT variant gate module in Verilog. Takes in a 16-bit input
//              and performs bitwise NOT, giving a 16-bit output.
module not16_gate(
    input wire [15:0] in,
    output wire [15:0] out
);
    not_gate my_not [15:0] (
        .in(in),
        .out(out)
    );
endmodule