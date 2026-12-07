module tb_mux32_gate;

    reg  [31:0] a;
    reg  [31:0] b;
    reg         sel;
    wire [31:0] out;

    integer i;

    mux32_gate uut (
        .a(a),
        .b(b),
        .sel(sel),
        .out(out)
    );

    task check_mux32(input [31:0] val_a, input [31:0] val_b, input val_sel);
        begin
            a   = val_a;
            b   = val_b;
            sel = val_sel;
            #10;
            if (out !== (val_sel ? val_b : val_a)) begin
                $display("FAIL at Time %0t: sel=%b | a=%b | b=%b | expected=%b | got=%b",
                         $time, sel, a, b, (val_sel ? val_b : val_a), out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: Basic boundary checks
        check_mux32(32'h0000_0000, 32'hFFFF_FFFF, 1'b0);
        check_mux32(32'h0000_0000, 32'hFFFF_FFFF, 1'b1);
        check_mux32(32'hFFFF_FFFF, 32'h0000_0000, 1'b0);
        check_mux32(32'hFFFF_FFFF, 32'h0000_0000, 1'b1);

        // Test case 2: Alternating patterns
        check_mux32(32'h5555_5555, 32'hAAAA_AAAA, 1'b0);
        check_mux32(32'h5555_5555, 32'hAAAA_AAAA, 1'b1);

        // Test case 3: Arbitrary values
        check_mux32(32'h1234_5678, 32'h8765_4321, 1'b0);
        check_mux32(32'h1234_5678, 32'h8765_4321, 1'b1);

        // Test case 4: Walking 1s on both inputs and select states
        for (i = 0; i < 32; i = i + 1) begin
            check_mux32((32'h0000_0001 << i), 32'h0000_0000, 1'b0);
            check_mux32((32'h0000_0001 << i), 32'h0000_0000, 1'b1);
            check_mux32(32'h0000_0000, (32'h0000_0001 << i), 1'b0);
            check_mux32(32'h0000_0000, (32'h0000_0001 << i), 1'b1);
        end

        // Test case 5: Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_mux32($random, $random, $random % 2);
        end

        $display("PASS: All mux32_gate test cases passed!");
        $finish(0);
    end
endmodule