// File: rtl/gates/nand_gate.v
// Description: A 2-input NAND gate module in Verilog. Outputs a low signal (0) 
//              only when both inputs are high (1).
module nand_gate(
    input wire a,
    input wire b,
    output wire out
);
    module and_gate(
        .a(a),
        .b(b),
        .out(temp_out)
    );
    endmodule

    assign out = ~temp_out;
endmodule