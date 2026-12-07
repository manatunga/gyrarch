module tb_and32_gate;

    reg  [31:0] a;
    reg  [31:0] b;
    wire [31:0] out;

    integer i;

    and32_gate uut (
        .a(a),
        .b(b),
        .out(out)
    );

    task check_and32(input [31:0] val_a, input [31:0] val_b);
        begin
            a = val_a;
            b = val_b;
            #10;
            if (out !== (val_a & val_b)) begin
                $display("FAIL at Time %0t: a=%b | b=%b | expected=%b | got=%b",
                         $time, a, b, (val_a & val_b), out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: All zeros
        check_and32(32'h0000_0000, 32'h0000_0000);

        // Test case 2: All ones
        check_and32(32'hFFFF_FFFF, 32'hFFFF_FFFF);

        // Test case 3: 0s AND 1s (and vice versa)
        check_and32(32'h0000_0000, 32'hFFFF_FFFF);
        check_and32(32'hFFFF_FFFF, 32'h0000_0000);

        // Test case 4: Alternating complementary patterns (result should be 0)
        check_and32(32'h5555_5555, 32'hAAAA_AAAA);

        // Test case 5: Alternating identical patterns
        check_and32(32'h5555_5555, 32'h5555_5555);
        check_and32(32'hAAAA_AAAA, 32'hAAAA_AAAA);

        // Test case 6: Half-word and byte masking
        check_and32(32'h1234_5678, 32'h0000_FFFF);
        check_and32(32'h1234_5678, 32'hFFFF_0000);
        check_and32(32'h1234_5678, 32'h00FF_00FF);

        // Test case 7: Walking 1s across all 32 bit positions
        for (i = 0; i < 32; i = i + 1) begin
            check_and32(32'hFFFF_FFFF, (32'h0000_0001 << i));
            check_and32((32'h0000_0001 << i), (32'h0000_0001 << i));
        end

        // Test case 8: Constrained random vectors ($random returns a 32-bit value)
        for (i = 0; i < 1000; i = i + 1) begin
            check_and32($random, $random);
        end

        $display("PASS: All and32_gate test cases passed!");
        $finish(0);
    end
endmodule