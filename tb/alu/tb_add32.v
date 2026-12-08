module tb_add32;

    reg  [31:0] a;
    reg  [31:0] b;
    reg         cin;
    wire [31:0] sum;
    wire        cout;

    integer i;

    add32 uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    task check_add32(
        input [31:0] val_a,
        input [31:0] val_b,
        input        val_cin
    );
        reg [32:0] expected; // 33-bit result holds {cout, sum[31:0]}
        begin
            a   = val_a;
            b   = val_b;
            cin = val_cin;
            expected = {1'b0, val_a} + {1'b0, val_b} + {32'b0, val_cin};
            #10;
            if ({cout, sum} !== expected) begin
                $display("FAIL [add32] at Time %0t: a=%h | b=%h | cin=%b | expected={cout:%b, sum:%h} | got={cout:%b, sum:%h}",
                         $time, a, b, cin, expected[32], expected[31:0], cout, sum);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Basic zero & identity cases
        check_add32(32'h0000_0000, 32'h0000_0000, 1'b0);
        check_add32(32'h0000_0000, 32'h0000_0000, 1'b1);
        check_add32(32'h1234_5678, 32'h0000_0000, 1'b0);
        check_add32(32'h0000_0000, 32'h8765_4321, 1'b0);

        // Full 32-bit ripple carry chain (0xFFFFFFFF + 1 -> sum=0, cout=1)
        check_add32(32'hFFFF_FFFF, 32'h0000_0001, 1'b0);
        check_add32(32'hFFFF_FFFF, 32'h0000_0000, 1'b1);
        check_add32(32'hFFFF_FFFF, 32'hFFFF_FFFF, 1'b1);

        // Signed overflow boundary (0x7FFFFFFF + 1 -> 0x80000000, cout=0)
        check_add32(32'h7FFF_FFFF, 32'h0000_0001, 1'b0);

        // Two's complement subtraction checks (a + ~b + 1)
        check_add32(32'd50, ~32'd20, 1'b1); // 50 - 20 = 30 (cout=1)
        check_add32(32'd20, ~32'd20, 1'b1); // 20 - 20 = 0  (cout=1)
        check_add32(32'd10, ~32'd25, 1'b1); // 10 - 25 = -15 (0xFFFFFFF1, cout=0)

        // Walking 1s across all 32 bit positions
        for (i = 0; i < 32; i = i + 1) begin
            check_add32((32'h0000_0001 << i), (32'h0000_0001 << i), 1'b0);
            check_add32((32'h0000_0001 << i), 32'hFFFF_FFFF, 1'b0);
        end

        // Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_add32($random, $random, i[0]);
        end

        $display("PASS: All add32 test cases passed!");
        $finish(0);
    end
endmodule