module tb_or32way_gate;

    reg  [31:0] in;
    wire        out;

    integer i;

    or32way_gate uut (
        .in(in),
        .out(out)
    );

    task check_or32way(input [31:0] val_in);
        reg expected;
        begin
            in = val_in;
            expected = |val_in; // Reduction OR: 0 only when all 32 bits are 0
            #10;
            if (out !== expected) begin
                $display("FAIL [or32way_gate] at Time %0t: in=%h (%b) | expected=%b | got=%b",
                         $time, in, in, expected, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: The ONLY input combination that must output 0
        check_or32way(32'h0000_0000);

        // Test case 2: All ones
        check_or32way(32'hFFFF_FFFF);

        // Test case 3: Alternating patterns
        check_or32way(32'h5555_5555);
        check_or32way(32'hAAAA_AAAA);

        // Test case 4: Single byte / half-word active
        check_or32way(32'h0000_00FF);
        check_or32way(32'h0000_FF00);
        check_or32way(32'h00FF_0000);
        check_or32way(32'hFF00_0000);

        // Test case 5: Walking 1s (verifies all 32 leaf paths through the 5-stage tree)
        for (i = 0; i < 32; i = i + 1) begin
            check_or32way(32'h0000_0001 << i);
        end

        // Test case 6: Walking 0s
        for (i = 0; i < 32; i = i + 1) begin
            check_or32way(~(32'h0000_0001 << i));
        end

        // Test case 7: Constrained random 32-bit vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_or32way($random);
        end

        $display("PASS: All or32way_gate test cases passed!");
        $finish(0);
    end
endmodule