// File: rtl/gates/mux_gate.v
// Description: A 2-to-1 MUX gate module in Verilog. Outputs 'a' if sel is 
//              low (0), or 'b' if sel is high (1).
module mux_gate(
    input wire a,
    input wire b,
    input wire sel,
    output wire out
);
    wire not_sel;

    not_gate my_not (
        .in(sel),
        .out(not_sel)
    );

    wire and_1;
    wire and_2;

    and_gate my_and [1:0] (
        .a({a, sel}),
        .b({not_sel, b}),
        .out({and_1, and_2})
    );

    or_gate my_or (
        .a(and_1),
        .b(and_2),
        .out(out)
    );
endmodule