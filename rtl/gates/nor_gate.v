// File: rtl/gates/nor_gate.v
// Description: A 2-input NOR gate module in Verilog. Outputs a high signal (1)
//              only when both inputs are low (0).
module nor_gate(
    input wire a,
    input wire b,
    output wire out
);
    wire temp_out;

    or_gate my_or (
        .a(a),
        .b(b),
        .out(temp_out)
    );

    not_gate my_not (
        .in(temp_out),
        .out(out)
    );
endmodule