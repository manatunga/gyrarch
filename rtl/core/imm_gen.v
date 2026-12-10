// File: rtl/core/imm_gen.v
// Description: The Immediate Generation module in Verilog. It ensures
//              the correct intepretation and manipulation of immediate
//              values during instruction execution (I-, S-, B-, U-
//              and J-Type). Takes in a 32-bit instruction, a 3-bit sel
//              signal given by the decoder, and returns a 32-bit immediate-
//              extended output.
module imm_gen(
    input wire [31:0] inst,
    input wire [2:0] sel,
    output wire [31:0] out
);
    wire [31:0] imm_i;
    wire [31:0] imm_s;
    wire [31:0] imm_b;
    wire [31:0] imm_u;
    wire [31:0] imm_j;

    assign imm_i = {{20{inst[31]}}, inst[31:20]};
    assign imm_s = {{20{inst[31]}}, inst[31:25], inst[11:7]};
    assign imm_b = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};
    assign imm_u = {inst[31:12], 12'b0};
    assign imm_j = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};

    mux8way32_gate imm_choice (
        .a(imm_i),
        .b(imm_s),
        .c(imm_b),
        .d(imm_u),
        .e(imm_j),
        .f(32'b0),
        .g(32'b0),
        .h(32'b0),
        .sel(sel),
        .out(out)
    );
endmodule