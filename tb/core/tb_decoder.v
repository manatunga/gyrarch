module tb_decoder;

    reg  [31:0] inst;
    wire        reg_write;
    wire        mem_write;
    wire        is_branch;
    wire        jump;
    wire [2:0]  imm_sel;
    wire        alu_src_a;
    wire        alu_src_b;
    wire [3:0]  alu_op;
    wire [1:0]  wb_sel;

    decoder uut (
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

    task check_dec(
        input [31:0] val_inst,
        input        exp_rw,
        input        exp_mw,
        input        exp_br,
        input        exp_jmp,
        input [2:0]  exp_imm,
        input        exp_src_a,
        input        exp_src_b,
        input [3:0]  exp_alu,
        input [1:0]  exp_wb
    );
        begin
            inst = val_inst;
            #10;
            if ({reg_write, mem_write, is_branch, jump, imm_sel, alu_src_a, alu_src_b, alu_op, wb_sel} !==
                {exp_rw, exp_mw, exp_br, exp_jmp, exp_imm, exp_src_a, exp_src_b, exp_alu, exp_wb}) begin
                $display("FAIL [decoder] at Time %0t: opcode=%b | got={rw:%b, mw:%b, br:%b, jmp:%b, imm:%b, srcA:%b, srcB:%b, alu:%b, wb:%b}",
                         $time, inst[6:0], reg_write, mem_write, is_branch, jump, imm_sel, alu_src_a, alu_src_b, alu_op, wb_sel);
                $finish(1);
            end
        end
    endtask

    initial begin
        // 1. R-Type: ADD (funct7[5]=0, funct3=000) & SUB (funct7[5]=1, funct3=000)
        check_dec({7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b0, 4'b0000, 2'b00);
        check_dec({7'b0100000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b0, 4'b1000, 2'b00);

        // 2. I-Type Math: ADDI with negative imm (bit 30=1 MUST NOT trigger SUB -> alu_op=0000)
        check_dec({12'hFFF, 5'd1, 3'b000, 5'd2, 7'b0010011}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b1, 4'b0000, 2'b00);
        //    I-Type Shift: SRLI (bit 30=0, funct3=101 -> 0101) & SRAI (bit 30=1, funct3=101 -> 1101)
        check_dec({7'b0000000, 5'd4, 5'd1, 3'b101, 5'd2, 7'b0010011}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b1, 4'b0101, 2'b00);
        check_dec({7'b0100000, 5'd4, 5'd1, 3'b101, 5'd2, 7'b0010011}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b1, 4'b1101, 2'b00);

        // 3. Load: LW (opcode=0000011)
        check_dec({12'd8, 5'd1, 3'b010, 5'd2, 7'b0000011}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b1, 4'b0000, 2'b01);

        // 4. Store: SW (opcode=0100011)
        check_dec({7'd0, 5'd2, 5'd1, 3'b010, 5'd8, 7'b0100011}, 1'b0, 1'b1, 1'b0, 1'b0, 3'b001, 1'b0, 1'b1, 4'b0000, 2'b00);

        // 5. Branch: BEQ (opcode=1100011)
        check_dec({7'd0, 5'd2, 5'd1, 3'b000, 5'd4, 7'b1100011}, 1'b0, 1'b0, 1'b1, 1'b0, 3'b010, 1'b1, 1'b1, 4'b0000, 2'b00);

        // 6. LUI (opcode=0110111) & AUIPC (opcode=0010111)
        check_dec({20'h12345, 5'd1, 7'b0110111}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b011, 1'b0, 1'b1, 4'b0000, 2'b11);
        check_dec({20'h12345, 5'd1, 7'b0010111}, 1'b1, 1'b0, 1'b0, 1'b0, 3'b011, 1'b1, 1'b1, 4'b0000, 2'b00);

        // 7. JAL (opcode=1101111) & JALR (opcode=1100111)
        check_dec({20'h00010, 5'd1, 7'b1101111}, 1'b1, 1'b0, 1'b0, 1'b1, 3'b100, 1'b1, 1'b1, 4'b0000, 2'b10);
        check_dec({12'd4, 5'd1, 3'b000, 5'd2, 7'b1100111}, 1'b1, 1'b0, 1'b0, 1'b1, 3'b000, 1'b0, 1'b1, 4'b0000, 2'b10);

        // 8. Unknown / invalid opcode -> all control signals safely default to 0
        check_dec(32'h0000_0000, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, 1'b0, 1'b0, 4'b0000, 2'b00);

        $display("PASS: All decoder test cases passed!");
        $finish(0);
    end
endmodule