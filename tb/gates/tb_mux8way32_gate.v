module tb_mux8way32_gate;

    reg  [31:0] a, b, c, d, e, f, g, h;
    reg  [2:0]  sel;
    wire [31:0] out;

    integer i, ch;

    mux8way32_gate uut (
        .a(a), .b(b), .c(c), .d(d),
        .e(e), .f(f), .g(g), .h(h),
        .sel(sel),
        .out(out)
    );

    task check_mux8way32(
        input [31:0] val_a, val_b, val_c, val_d,
        input [31:0] val_e, val_f, val_g, val_h,
        input [2:0]  val_sel
    );
        reg [31:0] expected;
        begin
            a = val_a; b = val_b; c = val_c; d = val_d;
            e = val_e; f = val_f; g = val_g; h = val_h;
            sel = val_sel;

            case (val_sel)
                3'b000: expected = val_a;
                3'b001: expected = val_b;
                3'b010: expected = val_c;
                3'b011: expected = val_d;
                3'b100: expected = val_e;
                3'b101: expected = val_f;
                3'b110: expected = val_g;
                3'b111: expected = val_h;
            endcase

            #10;
            if (out !== expected) begin
                $display("FAIL [mux8way32_gate] at Time %0t: sel=%b | expected=%h | got=%h",
                         $time, sel, expected, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Test 1: Distinct recognizable hex pattern on every channel across all 8 sel values
        for (ch = 0; ch < 8; ch = ch + 1) begin
            check_mux8way32(
                32'h1111_1111, 32'h2222_2222, 32'h3333_3333, 32'h4444_4444,
                32'h5555_5555, 32'h6666_6666, 32'h7777_7777, 32'h8888_8888,
                ch[2:0]
            );
        end

        // Test 2: One-hot channel isolation (ensures inactive channels never bleed through)
        for (ch = 0; ch < 8; ch = ch + 1) begin
            check_mux8way32(
                (ch == 0) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 1) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 2) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 3) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 4) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 5) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 6) ? 32'hFFFF_FFFF : 32'h0,
                (ch == 7) ? 32'hFFFF_FFFF : 32'h0,
                ch[2:0]
            );
        end

        // Test 3: Walking 1s across all 32 bits on every channel
        for (ch = 0; ch < 8; ch = ch + 1) begin
            for (i = 0; i < 32; i = i + 1) begin
                check_mux8way32(
                    (ch == 0) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 1) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 2) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 3) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 4) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 5) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 6) ? (32'h0000_0001 << i) : 32'h0,
                    (ch == 7) ? (32'h0000_0001 << i) : 32'h0,
                    ch[2:0]
                );
            end
        end

        // Test 4: Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_mux8way32(
                $random, $random, $random, $random,
                $random, $random, $random, $random,
                i[2:0]
            );
        end

        $display("PASS: All mux8way32_gate test cases passed!");
        $finish(0);
    end
endmodule