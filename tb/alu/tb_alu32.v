module tb_alu32;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_op;
    wire [31:0] out;
    wire        zero;

    integer i;

    // RV32I {funct7[5], funct3[2:0]} encodings
    localparam OP_ADD  = 4'b0000;
    localparam OP_SUB  = 4'b1000;
    localparam OP_SLL  = 4'b0001;
    localparam OP_SLT  = 4'b0010;
    localparam OP_SLTU = 4'b0011;
    localparam OP_XOR  = 4'b0100;
    localparam OP_SRL  = 4'b0101;
    localparam OP_SRA  = 4'b1101;
    localparam OP_OR   = 4'b0110;
    localparam OP_AND  = 4'b0111;

    alu32 uut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .out(out),
        .zero(zero)
    );

    task check_alu32(
        input [31:0] val_a,
        input [31:0] val_b,
        input [3:0]  val_op
    );
        reg [31:0] expected_out;
        reg        expected_zero;
        begin
            a      = val_a;
            b      = val_b;
            alu_op = val_op;

            case (val_op)
                OP_ADD:  expected_out = val_a + val_b;
                OP_SUB:  expected_out = val_a - val_b;
                OP_SLL:  expected_out = val_a << val_b[4:0];
                OP_SLT:  expected_out = ($signed(val_a) < $signed(val_b)) ? 32'd1 : 32'd0;
                OP_SLTU: expected_out = (val_a < val_b) ? 32'd1 : 32'd0;
                OP_XOR:  expected_out = val_a ^ val_b;
                OP_SRL:  expected_out = val_a >> val_b[4:0];
                OP_SRA:  expected_out = $signed(val_a) >>> val_b[4:0];
                OP_OR:   expected_out = val_a | val_b;
                OP_AND:  expected_out = val_a & val_b;
                default: expected_out = 32'd0;
            endcase

            expected_zero = (expected_out == 32'd0);
            #10;

            if (out !== expected_out || zero !== expected_zero) begin
                $display("FAIL [alu32] at Time %0t: op=%b | a=%h | b=%h | expected={zero:%b, out:%h} | got={zero:%b, out:%h}",
                         $time, alu_op, a, b, expected_zero, expected_out, zero, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // 1. ADD & SUB (including zero flag check)
        check_alu32(32'd15, 32'd27, OP_ADD);
        check_alu32(32'hFFFF_FFFF, 32'd1, OP_ADD);   // Wrap to 0 -> zero=1
        check_alu32(32'd50, 32'd20, OP_SUB);
        check_alu32(32'd42, 32'd42, OP_SUB);         // Equal -> 0, zero=1
        check_alu32(32'd10, 32'd25, OP_SUB);         // Negative result

        // 2. Signed (SLT) vs Unsigned (SLTU) critical corner cases
        // -1 (0xFFFF_FFFF) vs +1 (0x0000_0001): signed -1 < 1 (1), unsigned 0xFFFFFFFF < 1 (0)
        check_alu32(32'hFFFF_FFFF, 32'h0000_0001, OP_SLT);
        check_alu32(32'hFFFF_FFFF, 32'h0000_0001, OP_SLTU);
        check_alu32(32'h0000_0001, 32'hFFFF_FFFF, OP_SLT);
        check_alu32(32'h0000_0001, 32'hFFFF_FFFF, OP_SLTU);
        // Signed overflow boundary: 0x8000_0000 (INT_MIN) vs 0x7FFF_FFFF (INT_MAX)
        check_alu32(32'h8000_0000, 32'h7FFF_FFFF, OP_SLT);
        check_alu32(32'h8000_0000, 32'h7FFF_FFFF, OP_SLTU);
        // Equal values
        check_alu32(32'h1234_5678, 32'h1234_5678, OP_SLT);
        check_alu32(32'h1234_5678, 32'h1234_5678, OP_SLTU);

        // 3. Shifts (SLL, SRL, SRA)
        check_alu32(32'h0000_0001, 32'd31, OP_SLL);
        check_alu32(32'h8000_0000, 32'd4,  OP_SRL);
        check_alu32(32'h8000_0000, 32'd4,  OP_SRA);
        check_alu32(32'h7FFF_FFFF, 32'd4,  OP_SRA);

        // 4. Bitwise (XOR, OR, AND)
        check_alu32(32'hA5A5_5A5A, 32'h5A5A_A5A5, OP_XOR);
        check_alu32(32'hA5A5_5A5A, 32'hA5A5_5A5A, OP_XOR); // Self-XOR -> 0, zero=1
        check_alu32(32'hF0F0_0F0F, 32'h0F0F_F0F0, OP_OR);
        check_alu32(32'hF0F0_0F0F, 32'h0F0F_F0F0, OP_AND); // Disjoint -> 0, zero=1

        // 5. Random vectors across all 10 RV32I ALU operations
        for (i = 0; i < 500; i = i + 1) begin
            check_alu32($random, $random, OP_ADD);
            check_alu32($random, $random, OP_SUB);
            check_alu32($random, $random, OP_SLL);
            check_alu32($random, $random, OP_SLT);
            check_alu32($random, $random, OP_SLTU);
            check_alu32($random, $random, OP_XOR);
            check_alu32($random, $random, OP_SRL);
            check_alu32($random, $random, OP_SRA);
            check_alu32($random, $random, OP_OR);
            check_alu32($random, $random, OP_AND);
        end

        $display("PASS: All alu32 test cases passed!");
        $finish(0);
    end
endmodule