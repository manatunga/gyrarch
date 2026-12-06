// File: rtl/gates/or_gate.v
// Description: A 2-input OR gate module in Verilog. Outputs a high signal (1)
//             when at least one of the inputs is high (1).
module or_gate(
    input wire a,
    input wire b,
    output wire out
);
    assign out = a | b;
endmodule