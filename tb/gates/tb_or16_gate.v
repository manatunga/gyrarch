module tb_or16_gate;

    reg  [15:0] a;
    reg  [15:0] b;
    wire [15:0] out;

    integer i;

    or16_gate uut (
        .a(a),
        .b(b),
        .out(out)
    );

    task check_or16(input [15:0] val_a, input [15:0] val_b);
        begin
            a = val_a;
            b = val_b;
            #10;
            if (out !== (val_a | val_b)) begin
                $display("FAIL at Time %0t: a=%b | b=%b | expected=%b | got=%b",
                         $time, a, b, (val_a | val_b), out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: All zeros
        check_or16(16'h0000, 16'h0000);

        // Test case 2: All ones
        check_or16(16'hFFFF, 16'hFFFF);

        // Test case 3: 0s OR 1s (and vice versa)
        check_or16(16'h0000, 16'hFFFF);
        check_or16(16'hFFFF, 16'h0000);

        // Test case 4: Alternating complementary patterns (result should be FFFF)
        check_or16(16'b0101_0101_0101_0101, 16'b1010_1010_1010_1010);

        // Test case 5: Alternating identical patterns
        check_or16(16'b0101_0101_0101_0101, 16'b0101_0101_0101_0101);
        check_or16(16'b1010_1010_1010_1010, 16'b1010_1010_1010_1010);

        // Test case 6: Combining upper and lower bytes
        check_or16(16'h0034, 16'h1200);

        // Test case 7: Walking 1s across all 16 bit positions
        for (i = 0; i < 16; i = i + 1) begin
            check_or16(16'h0000, (16'h0001 << i));
            check_or16((16'h0001 << i), (16'h0001 << i));
        end

        // Test case 8: Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_or16($random, $random);
        end

        $display("PASS: All or16_gate test cases passed!");
        $finish(0);
    end
endmodule