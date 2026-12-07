module tb_mux16_gate;

    reg  [15:0] a;
    reg  [15:0] b;
    reg         sel;
    wire [15:0] out;

    integer i;

    mux16_gate uut (
        .a(a),
        .b(b),
        .sel(sel),
        .out(out)
    );

    task check_mux16(input [15:0] val_a, input [15:0] val_b, input val_sel);
        reg [15:0] expected;
        begin
            a   = val_a;
            b   = val_b;
            sel = val_sel;
            expected = val_sel ? val_b : val_a;
            #10;
            if (out !== expected) begin
                $display("FAIL at Time %0t: sel=%b | a=%b | b=%b | expected=%b | got=%b",
                         $time, sel, a, b, expected, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test case 1: Both inputs 0
        check_mux16(16'h0000, 16'h0000, 1'b0);
        check_mux16(16'h0000, 16'h0000, 1'b1);

        // Test case 2: Both inputs 1
        check_mux16(16'hFFFF, 16'hFFFF, 1'b0);
        check_mux16(16'hFFFF, 16'hFFFF, 1'b1);

        // Test case 3: Distinct inputs (a=0000, b=FFFF)
        check_mux16(16'h0000, 16'hFFFF, 1'b0);
        check_mux16(16'h0000, 16'hFFFF, 1'b1);

        // Test case 4: Distinct inputs (a=FFFF, b=0000)
        check_mux16(16'hFFFF, 16'h0000, 1'b0);
        check_mux16(16'hFFFF, 16'h0000, 1'b1);

        // Test case 5: Complementary alternating patterns
        check_mux16(16'b0101_0101_0101_0101, 16'b1010_1010_1010_1010, 1'b0);
        check_mux16(16'b0101_0101_0101_0101, 16'b1010_1010_1010_1010, 1'b1);

        // Test case 6: Walking 1s on a and b independently (verifies sel fans out to all 16 bits)
        for (i = 0; i < 16; i = i + 1) begin
            check_mux16((16'h0001 << i), 16'h0000, 1'b0);
            check_mux16((16'h0001 << i), 16'h0000, 1'b1);
            check_mux16(16'h0000, (16'h0001 << i), 1'b0);
            check_mux16(16'h0000, (16'h0001 << i), 1'b1);
        end

        // Test case 7: Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_mux16($random, $random, i[0]);
        end

        $display("PASS: All mux16_gate test cases passed!");
        $finish(0);
    end
endmodule
