module tb_xor32_gate;

    reg  [31:0] a;
    reg  [31:0] b;
    wire [31:0] out;

    integer i;

    xor32_gate uut (
        .a(a),
        .b(b),
        .out(out)
    );

    task check_xor32(input [31:0] val_a, input [31:0] val_b);
        begin
            a = val_a;
            b = val_b;
            #10;
            if (out !== (val_a ^ val_b)) begin
                $display("FAIL at Time %0t: a=%b | b=%b | expected=%b | got=%b",
                         $time, a, b, (val_a ^ val_b), out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: Identical inputs (result should always be 0)
        check_xor32(32'h0000_0000, 32'h0000_0000);
        check_xor32(32'hFFFF_FFFF, 32'hFFFF_FFFF);
        check_xor32(32'h1234_5678, 32'h1234_5678);

        // Test case 2: Bit inversion (XOR with all 1s flips every bit)
        check_xor32(32'h0000_0000, 32'hFFFF_FFFF);
        check_xor32(32'hFFFF_FFFF, 32'h0000_0000);
        check_xor32(32'h1234_5678, 32'hFFFF_FFFF);

        // Test case 3: Alternating complementary patterns (result should be all 1s)
        check_xor32(32'h5555_5555, 32'hAAAA_AAAA);

        // Test case 4: Alternating identical patterns (result should be 0)
        check_xor32(32'h5555_5555, 32'h5555_5555);
        check_xor32(32'hAAAA_AAAA, 32'hAAAA_AAAA);

        // Test case 5: Walking 1s across all 32 bit positions
        for (i = 0; i < 32; i = i + 1) begin
            check_xor32(32'h0000_0000, (32'h0000_0001 << i));
            check_xor32(32'hFFFF_FFFF, (32'h0000_0001 << i));
            check_xor32((32'h0000_0001 << i), (32'h0000_0001 << i));
        end

        // Test case 6: Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_xor32($random, $random);
        end

        $display("PASS: All xor32_gate test cases passed!");
        $finish(0);
    end
endmodule