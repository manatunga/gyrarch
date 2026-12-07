// File: rtl/gates/or32way_gate.v
// Description: A multi-way OR gate variant in Verilog. Takes 32 single-bit inputs,
//              and only returns a low signal (0) when all 32 inputs are low (0).
module or32way_gate(
    input wire [31:0] in,
    output wire out
);
    wire [15:0] s1;
    wire [7:0] s2;
    wire [3:0] s3;
    wire [1:0] s4;

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : stage1
            or_gate or1 (
                .a(in[2*i]),
                .b(in[2*i + 1]),
                .out(s1[i])
            );
        end
    endgenerate

    genvar j;
    generate
        for (j = 0; j < 8; j = j + 1) begin : stage2
            or_gate or2 (
                .a(s1[2*j]),
                .b(s1[2*j + 1]),
                .out(s2[j])
            );
        end
    endgenerate

    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : stage3
            or_gate or3 (
                .a(s2[2*k]),
                .b(s2[2*k + 1]),
                .out(s3[k])
            );
        end
    endgenerate

    genvar l;
    generate
        for (l = 0; l < 2; l = l + 1) begin : stage4
            or_gate or4 (
                .a(s3[2*l]),
                .b(s3[2*l + 1]),
                .out(s4[l])
            );
        end
    endgenerate

    or_gate or5 (
        .a(s4[0]),
        .b(s4[1]),
        .out(out)
    );
endmodule