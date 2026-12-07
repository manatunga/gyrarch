// File: rtl/gates/and_gate.v
// Description: A 2-input AND gate module in Verilog. Outputs a high signal (1)
//              only if both inputs are high (1).
module and_gate(
    input wire a,
    input wire b,
    output wire out
);
    assign out = a & b;
endmodule