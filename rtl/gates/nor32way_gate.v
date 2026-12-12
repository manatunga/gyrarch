// File: rtl/gates/or32way_gate.v
// Description: A multi-way NOR gate variant in Verilog. Takes 32 single-bit inputs,
//              and only returns a low signal (1) when all 32 inputs are low (0).
module nor32way_gate(
    input wire [31:0] in,
    output wire out
);
    wire or32way_out;

    or32way_gate or32way (
        .in(in),
        .out(or32way_out)
    );

    not_gate my_not (
        .in(or32way_out),
        .out(out)
    );
endmodule