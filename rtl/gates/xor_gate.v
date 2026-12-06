//File: rtl/gates/xor_gate.v
// Description: A 2-input XOR gate module in Verilog. Outputs a high signal (1)
//              when the inputs are different (one high and one low).
module xor_gate(
    input wire a,
    input wire b,
    output wire out
);
    assign out = a ^ b;
endmodule