module tb_not32_gate;

    reg  [31:0] in;
    wire [31:0] out;

    integer i;

    not32_gate uut (
        .in(in),
        .out(out)
    );

    task check_not32(input [31:0] val_in);
        begin
            in = val_in;
            #10;
            if (out !== (~val_in)) begin
                $display("FAIL at Time %0t: in=%b | expected=%b | got=%b",
                         $time, in, (~val_in), out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: All zeros -> All ones
        check_not32(32'h0000_0000);

        // Test case 2: All ones -> All zeros
        check_not32(32'hFFFF_FFFF);

        // Test case 3: Alternating patterns
        check_not32(32'h5555_5555);
        check_not32(32'hAAAA_AAAA);

        // Test case 4: Arbitrary hex patterns
        check_not32(32'h1234_5678);
        check_not32(32'hF0F0_0F0F);

        // Test case 5: Walking 1s across all 32 bit positions
        for (i = 0; i < 32; i = i + 1) begin
            check_not32(32'h0000_0001 << i);
        end

        // Test case 6: Walking 0s across all 32 bit positions
        for (i = 0; i < 32; i = i + 1) begin
            check_not32(~(32'h0000_0001 << i));
        end

        // Test case 7: Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_not32($random);
        end

        $display("PASS: All not32_gate test cases passed!");
        $finish(0);
    end
endmodule