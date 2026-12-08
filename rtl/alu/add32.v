// File: rtl/alu/add32.v
// Description: An ADD32 module in Verilog. Takes in 2 32-bit inputs, a single-bit
//              cin input, performs addition (or subtraction) and outputs a 32-bit
//              sum and a single-bit cout.
module add32(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire cin,
    output wire [31:0] sum,
    output wire cout
);
    wire [31:0] carry;

    full_adder full_adder0 (
        .a(a[0]),
        .b(b[0]),
        .c(cin),
        .sum(sum[0]),
        .carry(carry[0])
    );

    genvar i;
    generate
        for (i = 0; i < 31; i = i + 1) begin : upper_add
            full_adder full_adder_rest (
                .a(a[i + 1]),
                .b(b[i + 1]),
                .c(carry[i]),
                .sum(sum[i + 1]),
                .carry(carry[i + 1])
            );
        end
    endgenerate

    assign cout = carry[31];
endmodule