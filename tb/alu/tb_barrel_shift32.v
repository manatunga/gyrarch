module tb_barrel_shift32;

    reg  [31:0] in;
    reg  [4:0]  shamt;
    reg  [1:0]  mode;
    wire [31:0] out;

    integer i, s;

    barrel_shift32 uut (
        .in(in),
        .shamt(shamt),
        .mode(mode),
        .out(out)
    );

    task check_shift(
        input [31:0] val_in,
        input [4:0]  val_shamt,
        input [1:0]  val_mode
    );
        reg [31:0] expected;
        begin
            in    = val_in;
            shamt = val_shamt;
            mode  = val_mode;

            case (val_mode)
                2'b00, 2'b01: expected = val_in << val_shamt;                // SLL
                2'b10:        expected = val_in >> val_shamt;                // SRL
                2'b11:        expected = $signed(val_in) >>> val_shamt;      // SRA
            endcase

            #10;
            if (out !== expected) begin
                $display("FAIL [barrel_shift32] at Time %0t: mode=%b | shamt=%0d | in=%h | expected=%h | got=%h",
                         $time, mode, shamt, in, expected, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test 1: Sweep all 32 shift amounts (0..31) across SLL, SRL, and SRA
        // Using negative MSB (0x8000_0001) and mixed pattern (0xA5A5_5A5A)
        for (s = 0; s < 32; s = s + 1) begin
            // SLL (mode 00)
            check_shift(32'h0000_0001, s[4:0], 2'b00);
            check_shift(32'h8000_0001, s[4:0], 2'b00);
            check_shift(32'hA5A5_5A5A, s[4:0], 2'b00);

            // SRL (mode 10) - must shift in 0s even when MSB=1
            check_shift(32'h8000_0000, s[4:0], 2'b10);
            check_shift(32'hFFFF_FFFF, s[4:0], 2'b10);
            check_shift(32'hA5A5_5A5A, s[4:0], 2'b10);

            // SRA (mode 11) - must preserve sign bit (1 when MSB=1, 0 when MSB=0)
            check_shift(32'h8000_0000, s[4:0], 2'b11);
            check_shift(32'h7FFF_FFFF, s[4:0], 2'b11);
            check_shift(32'hA5A5_5A5A, s[4:0], 2'b11);
        end

        // Test 2: Constrained random vectors across all modes and shift amounts
        for (i = 0; i < 1000; i = i + 1) begin
            check_shift($random, i[4:0], 2'b00);
            check_shift($random, i[4:0], 2'b10);
            check_shift($random, i[4:0], 2'b11);
        end

        $display("PASS: All barrel_shift32 test cases passed!");
        $finish(0);
    end
endmodule