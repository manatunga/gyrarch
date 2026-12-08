// File: rtl/alu/inc32.v
// Description: An INC32 module in Verilog. Takes in 1 32-bit input, and
//              increments it by 1 before returning it as output.
module inc32(
    input wire [31:0] in,
    output wire [31:0] out
);
    wire [31:0] carry;

    half_adder half_adder0 (
        .a(in[0]),
        .b(1'b1),
        .sum(out[0]),
        .carry(carry[0])
    );

    genvar i;
    generate
        for (i = 0; i < 31; i = i + 1) begin : upper_add
            half_adder half_adder_upper (
                .a(in[i + 1]),
                .b(carry[i]),
                .sum(out[i + 1]),
                .carry(carry[i + 1])
            );
        end
    endgenerate
endmodule