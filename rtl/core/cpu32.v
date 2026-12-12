// File: rtl/core/cpu32.v
// Description: The 32-bit Central Processing Unit top module in Verilog. It integrates the
//              instruction fetch, decode, execute, memory access, and write-back stages of 
//              the CPU. Takes instruction and data memory inputs, along with clock and reset
//              signals, and produces the necessary outputs for memory access and instruction fetching.
module cpu32(
    input wire clk,
    input wire rst,
    input wire [31:0] inst,
    input wire [31:0] dmem_rdata,
    output wire [31:0] imem_addr,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire [3:0] dmem_wstrb
);
    wire pc_load;
    wire [31:0] alu_out;
    wire [31:0] pc_out;
    wire [31:0] pc_plus_4;

    pc32 cpu_pc (
        .clk(clk),
        .rst(rst),
        .load(pc_load),
        .in(alu_out),
        .out(pc_out),
        .pc_plus_4(pc_plus_4)
    );

    assign imem_addr = pc_out;

    wire reg_write;
    wire mem_write;
    wire is_branch;
    wire jump;
    wire [2:0] imm_sel;
    wire alu_src_a;
    wire alu_src_b;
    wire [3:0] alu_op;
    wire [1:0] wb_sel;

    decoder cpu_decoder (
        .inst(inst),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .is_branch(is_branch),
        .jump(jump),
        .imm_sel(imm_sel),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_op(alu_op),
        .wb_sel(wb_sel)
    );

    wire [31:0] wd;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [4:0] rd;
    wire we;
    wire [31:0] rd1;
    wire [31:0] rd2;

    assign rs1 = inst[19:15];
    assign rs2 = inst[24:20];
    assign rd = inst[11:7];
    assign we = reg_write;

    regfile32 cpu_regfile (
        .clk(clk),
        .rst(rst),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    wire [31:0] imm_out;

    imm_gen cpu_imm_gen (
        .inst(inst),
        .sel(imm_sel),
        .out(imm_out)
    );

    wire [31:0] alu_a;
    wire [31:0] alu_b;
    wire zero;

    mux32_gate alu_which_a (
        .a(rd1),
        .b(pc_out),
        .sel(alu_src_a),
        .out(alu_a)
    );

    mux32_gate alu_which_b (
        .a(rd2),
        .b(imm_out),
        .sel(alu_src_b),
        .out(alu_b)
    );

    alu32 cpu_alu (
        .a(alu_a),
        .b(alu_b),
        .alu_op(alu_op),
        .out(alu_out),
        .zero(zero)
    );

    wire [2:0] funct3;
    wire take_branch;

    assign funct3 = inst[14:12];

    branch_unit cpu_branch_unit (
        .a(rd1),
        .b(rd2),
        .funct3(funct3),
        .is_branch(is_branch),
        .take_branch(take_branch)
    );

    or_gate branch_or_jump (
        .a(take_branch),
        .b(jump),
        .out(pc_load)
    );

    wire [31:0] load_data;

    lsu cpu_lsu (
        .addr(alu_out),
        .wdata_in(rd2),
        .rdata_in(dmem_rdata),
        .funct3(funct3),
        .mem_write(mem_write),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .load_data(load_data),
        .dmem_wstrb(dmem_wstrb)
    );

    mux4way32_gate cpu_write_back (
        .a(alu_out),
        .b(load_data),
        .c(pc_plus_4),
        .d(imm_out),
        .sel(wb_sel),
        .out(wd)
    );
endmodule
