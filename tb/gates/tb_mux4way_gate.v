module tb_mux4way_gate;

    reg        a, b, c, d;
    reg  [1:0] sel;
    wire       out;

    integer val, s;
    reg expected;

    mux4way_gate uut (
        .a(a), .b(b), .c(c), .d(d),
        .sel(sel),
        .out(out)
    );

    initial begin
        // Exhaustively sweep all 16 data combinations x 4 select values = 64 cases
        for (val = 0; val < 16; val = val + 1) begin
            {d, c, b, a} = val[3:0];
            for (s = 0; s < 4; s = s + 1) begin
                sel = s[1:0];
                case (sel)
                    2'b00: expected = a;
                    2'b01: expected = b;
                    2'b10: expected = c;
                    2'b11: expected = d;
                endcase
                #10;
                if (out !== expected) begin
                    $display("FAIL [mux4way_gate] at Time %0t: sel=%b | {d,c,b,a}=%b | expected=%b | got=%b",
                             $time, sel, {d, c, b, a}, expected, out);
                    $finish(1);
                end
            end
        end

        $display("PASS: All mux4way_gate test cases passed!");
        $finish(0);
    end
endmodule
