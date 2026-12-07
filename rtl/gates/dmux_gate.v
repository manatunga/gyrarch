// File: rtl/gates/dmux_gate.v
// Description: A 1-to-2 DMUX gate module (1 input and a selection input)
//              in Verilog. Routes 'in' to 'a' when 'sel' is low (0) while
//              'b' stays low, and routes 'in' to 'b' when 'sel' is high (1) 
//              while 'a' stays low.
module dmux_gate(
    input wire in,
    input wire sel,
    output wire a,
    output wire b
);
    wire not_sel;

    not_gate my_not (
        .in(sel),
        .out(not_sel)
    );

    and_gate my_and [1:0] (
        .a({in, in}),
        .b({not_sel, sel}),
        .out({a, b})
    );
endmodule