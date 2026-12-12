// File: rtl/core/decoder.v
// Description: The Decoder module in Verilog. Its task is to interpret and translate
//              binary representations of instructions to relevant control signals and
//              data values that can then be used by the rest of the CPU. Takes in a
//              single 32-bit instruction input, and returns the single-bit reg_write,
//              mem_write, is_branch, jump, alu_src_a, alu_src_b, the 3-bit imm_sel, the
//              2-bit wb_sel, and the 4-bit alu_op outputs.
module decoder(
    input wire [31:0] inst,
    output reg reg_write,
    output reg mem_write,
    output reg is_branch,
    output reg jump,
    output reg [2:0] imm_sel,
    output reg alu_src_a,
    output reg alu_src_b,
    output reg [3:0] alu_op,
    output reg [1:0] wb_sel
);
    wire [6:0] opcode;
    wire [2:0] funct3;
    wire funct7_bit5;

    assign opcode = inst[6:0];
    assign funct3 = inst[14:12];
    assign funct7_bit5 = inst[30];

    always @(*) begin : decoder_lookup
        reg_write = 1'b0;
        mem_write = 1'b0;
        is_branch = 1'b0;
        jump = 1'b0;
        imm_sel = 3'b000;
        alu_src_a = 1'b0;
        alu_src_b = 1'b0;
        alu_op = 4'b0000;
        wb_sel = 2'b00;

        case (opcode)
            7'b0110011: begin
                reg_write = 1'b1;
                alu_op = {funct7_bit5, funct3};
            end

            7'b0010011: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b000;
                alu_op = (funct3 == 3'b101) ? {funct7_bit5, funct3} : {1'b0, inst[14:12]};
            end

            7'b0000011: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b000;
                wb_sel = 2'b01;
            end

            7'b0100011: begin
                mem_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b001;
            end

            7'b1100011: begin
                is_branch = 1'b1;
                alu_src_a = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b010;
            end

            7'b0110111: begin
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b011;
                wb_sel = 2'b11;
            end

            7'b0010111: begin
                reg_write = 1'b1;
                alu_src_a = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b011;
            end

            7'b1101111: begin
                reg_write = 1'b1;
                jump = 1'b1;
                alu_src_a = 1'b1;
                alu_src_b = 1'b1;
                imm_sel = 3'b100;
                wb_sel = 2'b10;
            end

            7'b1100111: begin
                reg_write = 1'b1;
                jump = 1'b1;
                alu_src_b = 1'b1;
                wb_sel = 2'b10;
            end

            default: begin end
        endcase
    end
endmodule
        