module tb_imm_gen;

    reg  [31:0] inst;
    reg  [2:0]  sel;
    wire [31:0] out;

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    imm_gen uut (
        .inst(inst),
        .sel(sel),
        .out(out)
    );

    task check_imm(
        input [31:0] val_inst,
        input [2:0]  val_sel,
        input [31:0] expected_out
    );
        begin
            inst = val_inst;
            sel  = val_sel;
            #10;
            if (out !== expected_out) begin
                $display("FAIL [imm_gen] at Time %0t: sel=%b | inst=%h | expected=%h | got=%h",
                         $time, sel, inst, expected_out, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // 1. I-Type: ADDI x1, x2, +42  (imm[11:0] = 12'd42 = 0x02A)
        check_imm({12'd42, 5'd2, 3'b000, 5'd1, 7'b0010011}, IMM_I, 32'd42);
        //    I-Type: ADDI x1, x2, -15  (imm[11:0] = -15 = 12'hFF1)
        check_imm({-12'd15, 5'd2, 3'b000, 5'd1, 7'b0010011}, IMM_I, -32'd15);

        // 2. S-Type: SW x2, +64(x1)   (imm[11:0] = 12'd64 = 12'b0000010_00000)
        check_imm({7'b0000010, 5'd2, 5'd1, 3'b010, 5'b00000, 7'b0100011}, IMM_S, 32'd64);
        //    S-Type: SW x2, -8(x1)    (imm[11:0] = -8 = 12'hFF8 = 12'b1111111_11000)
        check_imm({7'b1111111, 5'd2, 5'd1, 3'b010, 5'b11000, 7'b0100011}, IMM_S, -32'd8);

        // 3. B-Type: BEQ x1, x2, +16  (imm[12:0] = 13'd16 = 13'b0_0_000000_1000_0)
        check_imm({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}, IMM_B, 32'd16);
        //    B-Type: BEQ x1, x2, -4   (imm[12:0] = -4 = 13'b1_1_111111_1110_0)
        check_imm({1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1110, 1'b1, 7'b1100011}, IMM_B, -32'd4);

        // 4. U-Type: LUI x1, 0x12345  (upper 20 bits = 20'h12345 -> 0x12345000)
        check_imm({20'h12345, 5'd1, 7'b0110111}, IMM_U, 32'h1234_5000);
        check_imm({20'hFFFFF, 5'd1, 7'b0110111}, IMM_U, 32'hFFFF_F000);

        // 5. J-Type: JAL x1, +32      (imm[20:0] = 21'd32 = 21'b0_00000000_0_0000010000_0)
        check_imm({1'b0, 10'b0000010000, 1'b0, 8'b00000000, 5'd1, 7'b1101111}, IMM_J, 32'd32);
        //    J-Type: JAL x1, -8       (imm[20:0] = -8 = 21'b1_11111111_1_1111111100_0)
        check_imm({1'b1, 10'b1111111100, 1'b1, 8'b11111111, 5'd1, 7'b1101111}, IMM_J, -32'd8);

        // 6. Unused mux channels (3'b101..3'b111) output 0
        check_imm(32'hFFFF_FFFF, 3'b101, 32'd0);
        check_imm(32'hFFFF_FFFF, 3'b110, 32'd0);
        check_imm(32'hFFFF_FFFF, 3'b111, 32'd0);

        $display("PASS: All imm_gen test cases passed!");
        $finish(0);
    end
endmodule