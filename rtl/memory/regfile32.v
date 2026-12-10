// File: rtl/memory/regfile32.v
// Description: The RV32I Resgister File containing the 32 general registers in Verilog.
//              It serves as the component for temporarily storing data, and each register
//              is 32 bits in size. Takes in a 1-bit clock signal, a 1-bit write-enable
//              input, a 1-bit reset input, 2 5-bit read addresses (rs1, rs2), a 5-bit
//              write destination address, and the 32-bit write data. It returns 2 async
//              32-bit read data as output.
module regfile32(
    input wire clk,
    input wire rst,
    input wire we,
    input wire [4:0] rs1,
    input wire [4:0] rs2,
    input wire [4:0] rd,
    input wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    wire [3:0] mid_load;
    wire [31:0] reg_load;

    dmux4way_gate decode1 (
        .in(we),
        .sel(rd[4:3]),
        .a(mid_load[0]),
        .b(mid_load[1]),
        .c(mid_load[2]),
        .d(mid_load[3])
    );

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : reg_loads
            dmux8way_gate decode2 (
                .in(mid_load[i]),
                .sel(rd[2:0]),
                .a(reg_load[8*i]),
                .b(reg_load[8*i + 1]),
                .c(reg_load[8*i + 2]),
                .d(reg_load[8*i + 3]),
                .e(reg_load[8*i + 4]),
                .f(reg_load[8*i + 5]),
                .g(reg_load[8*i + 6]),
                .h(reg_load[8*i + 7])
            );
        end
    endgenerate

    wire [31:0] reg_out [0:31];

    assign reg_out[0] = 32'b0;

    genvar j;
    generate
        for (j = 0; j < 31; j = j + 1) begin : registers
            reg32 register (
                .clk(clk),
                .rst(rst),
                .in(wd),
                .load(reg_load[j + 1]),
                .out(reg_out[j + 1])
            );
        end
    endgenerate

    wire [31:0] mid_rd1 [0:3];
    wire [31:0] mid_rd2 [0:3];

    genvar k;
    generate
        for (k = 0; k < 4; k = k + 1) begin : rd1_encode
            mux8way32_gate rd1_read1 (
                .a(reg_out[8*k]),
                .b(reg_out[8*k + 1]),
                .c(reg_out[8*k + 2]),
                .d(reg_out[8*k + 3]),
                .e(reg_out[8*k + 4]),
                .f(reg_out[8*k + 5]),
                .g(reg_out[8*k + 6]),
                .h(reg_out[8*k + 7]),
                .sel(rs1[2:0]),
                .out(mid_rd1[k])
            );
        end
    endgenerate

    genvar l;
    generate
        for (l = 0; l < 4; l = l + 1) begin : rd2_encode
            mux8way32_gate rd2_read1 (
                .a(reg_out[8*l]),
                .b(reg_out[8*l + 1]),
                .c(reg_out[8*l + 2]),
                .d(reg_out[8*l + 3]),
                .e(reg_out[8*l + 4]),
                .f(reg_out[8*l + 5]),
                .g(reg_out[8*l + 6]),
                .h(reg_out[8*l + 7]),
                .sel(rs2[2:0]),
                .out(mid_rd2[l])
            );
        end
    endgenerate

    mux4way32_gate rd1_read2 (
        .a(mid_rd1[0]),
        .b(mid_rd1[1]),
        .c(mid_rd1[2]),
        .d(mid_rd1[3]),
        .sel(rs1[4:3]),
        .out(rd1)
    );

    mux4way32_gate rd2_read2 (
        .a(mid_rd2[0]),
        .b(mid_rd2[1]),
        .c(mid_rd2[2]),
        .d(mid_rd2[3]),
        .sel(rs2[4:3]),
        .out(rd2)
    );
endmodule