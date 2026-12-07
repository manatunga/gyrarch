module tb_not16_gate;

    reg  [15:0] in;
    wire [15:0] out;

    integer i;

    not16_gate uut (
        .in(in),
        .out(out)
    );

    // Helper task to apply input, wait for propagation, and verify output
    task check_not16(input [15:0] test_val);
        begin
            in = test_val;
            #10;
            if (out !== ~test_val) begin
                $display("FAIL at Time %0t: in=%b (%h) | expected=%b | got=%b",
                         $time, in, in, ~test_val, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: All zeros
        check_not16(16'b0000_0000_0000_0000);

        // Test case 2: All ones
        check_not16(16'b1111_1111_1111_1111);

        // Test case 3: Alternating bits (0101...)
        check_not16(16'b0101_0101_0101_0101);

        // Test case 4: Alternating bits (1010...)
        check_not16(16'b1010_1010_1010_1010);

        // Test case 5: Lower byte 1s, upper byte 0s
        check_not16(16'b0000_0000_1111_1111);

        // Test case 6: Upper byte 1s, lower byte 0s
        check_not16(16'b1111_1111_0000_0000);

        // Test case 7: Walking 1s (catches swapped or shorted wires between bits)
        for (i = 0; i < 16; i = i + 1) begin
            check_not16(16'h0001 << i);
        end

        // Test case 8: Walking 0s
        for (i = 0; i < 16; i = i + 1) begin
            check_not16(~(16'h0001 << i));
        end

        // Test case 9: Exhaustive check of all 65,536 possible inputs
        for (i = 0; i < 65536; i = i + 1) begin
            check_not16(i[15:0]);
        end

        $display("PASS: All not16_gate test cases passed!");
        $finish(0);
    end
endmodule
