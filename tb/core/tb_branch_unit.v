module tb_branch_unit;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [2:0]  funct3;
    reg         is_branch;
    wire        take_branch;

    integer i;

    localparam BR_BEQ  = 3'b000;
    localparam BR_BNE  = 3'b001;
    localparam BR_BLT  = 3'b100;
    localparam BR_BGE  = 3'b101;
    localparam BR_BLTU = 3'b110;
    localparam BR_BGEU = 3'b111;

    branch_unit uut (
        .a(a),
        .b(b),
        .funct3(funct3),
        .is_branch(is_branch),
        .take_branch(take_branch)
    );

    task check_branch(
        input [31:0] val_a,
        input [31:0] val_b,
        input [2:0]  val_f3,
        input        val_en
    );
        reg cond;
        reg expected;
        begin
            a         = val_a;
            b         = val_b;
            funct3    = val_f3;
            is_branch = val_en;

            case (val_f3)
                BR_BEQ:  cond = (val_a == val_b);
                BR_BNE:  cond = (val_a != val_b);
                BR_BLT:  cond = ($signed(val_a) <  $signed(val_b));
                BR_BGE:  cond = ($signed(val_a) >= $signed(val_b));
                BR_BLTU: cond = (val_a <  val_b);
                BR_BGEU: cond = (val_a >= val_b);
                default: cond = 1'b0;
            endcase

            expected = val_en & cond;
            #10;

            if (take_branch !== expected) begin
                $display("FAIL [branch_unit] at Time %0t: en=%b | f3=%b | a=%h | b=%h | expected=%b | got=%b",
                         $time, is_branch, funct3, a, b, expected, take_branch);
                $finish(1);
            end
        end
    endtask

    initial begin
        // 1. Equal values (a == b = 0x1234_5678)
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BEQ,  1'b1);
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BNE,  1'b1);
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BLT,  1'b1);
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BGE,  1'b1);
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BLTU, 1'b1);
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BGEU, 1'b1);

        // 2. Signed vs Unsigned critical test: -1 (0xFFFF_FFFF) vs +1 (0x0000_0001)
        check_branch(32'hFFFF_FFFF, 32'h0000_0001, BR_BLT,  1'b1); // -1 < +1 (true)
        check_branch(32'hFFFF_FFFF, 32'h0000_0001, BR_BGE,  1'b1); // -1 >= +1 (false)
        check_branch(32'hFFFF_FFFF, 32'h0000_0001, BR_BLTU, 1'b1); // 0xFFFFFFFF < 1 (false)
        check_branch(32'hFFFF_FFFF, 32'h0000_0001, BR_BGEU, 1'b1); // 0xFFFFFFFF >= 1 (true)

        // 3. Signed overflow boundary: INT_MIN (0x8000_0000) vs INT_MAX (0x7FFF_FFFF)
        check_branch(32'h8000_0000, 32'h7FFF_FFFF, BR_BLT,  1'b1);
        check_branch(32'h8000_0000, 32'h7FFF_FFFF, BR_BGE,  1'b1);
        check_branch(32'h8000_0000, 32'h7FFF_FFFF, BR_BLTU, 1'b1);
        check_branch(32'h8000_0000, 32'h7FFF_FFFF, BR_BGEU, 1'b1);

        // 4. Unused funct3 codes (010, 011) must always return 0
        check_branch(32'h0000_0000, 32'h0000_0000, 3'b010, 1'b1);
        check_branch(32'hFFFF_FFFF, 32'h0000_0001, 3'b011, 1'b1);

        // 5. is_branch = 0 must suppress take_branch even when condition is true
        check_branch(32'h1234_5678, 32'h1234_5678, BR_BEQ, 1'b0);
        check_branch(32'hFFFF_FFFF, 32'h0000_0001, BR_BLT, 1'b0);

        // 6. Random vectors across all 6 branch types
        for (i = 0; i < 500; i = i + 1) begin
            check_branch($random, $random, BR_BEQ,  1'b1);
            check_branch($random, $random, BR_BNE,  1'b1);
            check_branch($random, $random, BR_BLT,  1'b1);
            check_branch($random, $random, BR_BGE,  1'b1);
            check_branch($random, $random, BR_BLTU, 1'b1);
            check_branch($random, $random, BR_BGEU, 1'b1);
        end

        $display("PASS: All branch_unit test cases passed!");
        $finish(0);
    end
endmodule