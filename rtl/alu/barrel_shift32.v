// File: rtl/alu/barrel_shift32.v
// Description: A BarrelShift32 module in Verilog. Takes in 1 32-bit input,
//              a 5-bit shamt input, a 2-bit mode input and outputs a shifted 
//              32-bit output accordingly.
module barrel_shift32(
    input wire [31:0] in,
    input wire [4:0] shamt,
    input wire [1:0] mode,
    output wire [31:0] out
);
    wire fill_bit;
    wire [31:0] left [0:4];
    wire [31:0] right [0:4];

    mux_gate mux_fill (
        .a(1'b0),
        .b(in[31]),
        .sel(mode[0]),
        .out(fill_bit)
    );

    mux32_gate mux32_left_first (
        .a(in),
        .b({in[30:0], 1'b0}),
        .sel(shamt[0]),
        .out(left[0])
    );

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : left_shift
            localparam SHIFT = 2**(i+1);
            localparam UPPER = 31 - SHIFT;
            mux32_gate mux32_left_rest (
                .a(left[i]),
                .b({left[i][UPPER:0], {(SHIFT){1'b0}}}),
                .sel(shamt[i + 1]),
                .out(left[i + 1])
            );
        end
    endgenerate

    mux32_gate mux32_right_first (
        .a(in),
        .b({fill_bit, in[31:1]}),
        .sel(shamt[0]),
        .out(right[0])
    );

    genvar j;
    generate
        for (j = 0; j < 4; j = j + 1) begin : right_shift
            localparam SHIFT = 2**(j+1);
            mux32_gate mux32_right (
                .a(right[j]),
                .b({{SHIFT{fill_bit}}, right[j][31:SHIFT]}),
                .sel(shamt[j + 1]),
                .out(right[j + 1])
            );
        end
    endgenerate

    mux32_gate mux32_final (
        .a(left[4]),
        .b(right[4]),
        .sel(mode[1]),
        .out(out)
    );
endmodule