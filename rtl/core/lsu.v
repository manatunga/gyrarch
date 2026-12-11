// File: rtl/core/lsu.v
// Description: The Load-Store Unit module in Verilog. Handles memory reads
//              (loads) and writes (stores) between registers & ALU and RAM.
//              Takes in a 32-bit byte address calculated by ALU, a 32-bit
//              store data from regfile32's rs2, 3-bit funct3 input, 1-bit
//              mem_write input from decoder, raw 32-bit word from external
//              RAM. Returns the word-aligned 32-bit address, reshaped 32-bit
//              word data, a 4-bit write strobe mask, and the cleaned-up 32-bit
//              number ready to be saved to rd.
module lsu(
    input wire [31:0] addr,
    input wire [31:0] wdata_in,
    input wire [31:0] rdata_in,
    input wire [2:0] funct3,
    input wire mem_write,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire [31:0] load_data,
    output wire [3:0] dmem_wstrb
);
    assign dmem_addr = {addr[31:2], 2'b00};

    mux4way32_gate store_reshape (
        .a({4{wdata_in[7:0]}}),
        .b({2{wdata_in[15:0]}}),
        .c({wdata_in[31:0]}),
        .d(32'b0),
        .sel(funct3[1:0]),
        .out(dmem_wdata)
    );

    wire [3:0] sb_strb;
    wire [3:0] sh_strb;

    dmux4way_gate sb_mask (
        .in(1'b1),
        .sel(addr[1:0]),
        .a(sb_strb[0]),
        .b(sb_strb[1]),
        .c(sb_strb[2]),
        .d(sb_strb[3])
    );

    wire low_half;
    wire high_half;

    dmux_gate sh_mask (
        .in(1'b1),
        .sel(addr[1]),
        .a(low_half),
        .b(high_half)
    );

    assign sh_strb = {high_half, high_half, low_half, low_half};

    wire [3:0] which_mask;

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : strb_masking
            mux4way_gate strb_mask (
                .a(sb_strb[i]),
                .b(sh_strb[i]),
                .c(1'b1),
                .d(1'b0),
                .sel(funct3[1:0]),
                .out(which_mask[i])
            );
        end
    endgenerate

    and_gate mem_write_check [3:0] (
        .a(which_mask),
        .b(mem_write),
        .out(dmem_wstrb)
    );

    wire [31:0] sel_byte_full;
    wire [7:0] sel_byte;

    mux4way32_gate target_byte (
        .a({24'b0, rdata_in[7:0]}),
        .b({24'b0, rdata_in[15:8]}),
        .c({24'b0, rdata_in[23:16]}),
        .d({24'b0, rdata_in[31:24]}),
        .sel(addr[1:0]),
        .out(sel_byte_full)
    );

    assign sel_byte = sel_byte_full[7:0];

    wire [31:0] sel_half_full;
    wire [15:0] sel_half;

    mux32_gate target_half (
        .a({16'b0, rdata_in[15:0]}),
        .b({16'b0, rdata_in[31:16]}),
        .sel(addr[1]),
        .out(sel_half_full)
    );

    assign sel_half = sel_half_full[15:0];

    wire byte_fill;
    wire half_fill;

    mux_gate mux_byte_fill (
        .a(sel_byte[7]),
        .b(1'b0),
        .sel(funct3[2]),
        .out(byte_fill)
    );

    mux_gate mux_half_fill (
        .a(sel_half[15]),
        .b(1'b0),
        .sel(funct3[2]),
        .out(half_fill)
    );

    wire [31:0] byte_ext;
    wire [31:0] half_ext;

    assign byte_ext = {{24{byte_fill}}, sel_byte};

    assign half_ext = {{16{half_fill}}, sel_half};

    mux4way32_gate load_width (
        .a(byte_ext),
        .b(half_ext),
        .c(rdata_in),
        .d(32'b0),
        .sel(funct3[1:0]),
        .out(load_data)
    );
endmodule