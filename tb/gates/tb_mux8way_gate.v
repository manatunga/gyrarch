module tb_mux8way_gate;

    reg        a, b, c, d, e, f, g, h;
    reg  [2:0] sel;
    wire       out;

    integer val, s;
    reg expected;

    mux8way_gate uut (
        .a(a), .b(b), .c(c), .d(d),
        .e(e), .f(f), .g(g), .h(h),
        .sel(sel),
        .out(out)
    );

    initial begin
        // Exhaustively sweep all 256 data combinations x 8 select values = 2,048 cases
        for (val = 0; val < 256; val = val + 1) begin
            {h, g, f, e, d, c, b, a} = val[7:0];
            for (s = 0; s < 8; s = s + 1) begin
                sel = s[2:0];
                case (sel)
                    3'b000: expected = a;
                    3'b001: expected = b;
                    3'b010: expected = c;
                    3'b011: expected = d;
                    3'b100: expected = e;
                    3'b101: expected = f;
                    3'b110: expected = g;
                    3'b111: expected = h;
                endcase
                #10;
                if (out !== expected) begin
                    $display("FAIL [mux8way_gate] at Time %0t: sel=%b | {h..a}=%b | expected=%b | got=%b",
                             $time, sel, {h, g, f, e, d, c, b, a}, expected, out);
                    $finish(1);
                end
            end
        end

        $display("PASS: All mux8way_gate test cases passed!");
        $finish(0);
    end
endmodule
