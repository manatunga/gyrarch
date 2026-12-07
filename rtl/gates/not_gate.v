// File: rtl/gates/not_gate.v
// Description: A single-input NOT gate moudle in Verilog. Outputs a high signal (1) 
//              when the input is low (0) and vice versa.
module not_gate(
    input wire in,
    output wire out
);
    assign out = ~in;
endmodule