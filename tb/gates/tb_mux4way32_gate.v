module tb_mux4way32_gate;

    reg  [31:0] a, b, c, d;
    reg  [1:0]  sel;
    wire [31:0] out;

    integer i;

    mux4way32_gate uut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel),
        .out(out)
    );

    task check_mux4way32(
        input [31:0] val_a,
        input [31:0] val_b,
        input [31:0] val_c,
        input [31:0] val_d,
        input [1:0]  val_sel
    );
        reg [31:0] expected;
        begin
            a   = val_a;
            b   = val_b;
            c   = val_c;
            d   = val_d;
            sel = val_sel;

            case (val_sel)
                2'b00: expected = val_a;
                2'b01: expected = val_b;
                2'b10: expected = val_c;
                2'b11: expected = val_d;
            endcase

            #10;
            if (out !== expected) begin
                $display("FAIL [mux4way32_gate] at Time %0t: sel=%b | expected=%h | got=%h",
                         $time, sel, expected, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Distinct recognizable hex patterns on each channel
        check_mux4way32(32'hAAAA_AAAA, 32'hBBBB_BBBB, 32'hCCCC_CCCC, 32'hDDDD_DDDD, 2'b00);
        check_mux4way32(32'hAAAA_AAAA, 32'hBBBB_BBBB, 32'hCCCC_CCCC, 32'hDDDD_DDDD, 2'b01);
        check_mux4way32(32'hAAAA_AAAA, 32'hBBBB_BBBB, 32'hCCCC_CCCC, 32'hDDDD_DDDD, 2'b10);
        check_mux4way32(32'hAAAA_AAAA, 32'hBBBB_BBBB, 32'hCCCC_CCCC, 32'hDDDD_DDDD, 2'b11);

        // One-hot isolation across channels (ensures non-selected channels don't bleed through)
        for (i = 0; i < 4; i = i + 1) begin
            check_mux4way32(32'hFFFF_FFFF, 32'h0000_0000, 32'h0000_0000, 32'h0000_0000, i[1:0]);
            check_mux4way32(32'h0000_0000, 32'hFFFF_FFFF, 32'h0000_0000, 32'h0000_0000, i[1:0]);
            check_mux4way32(32'h0000_0000, 32'h0000_0000, 32'hFFFF_FFFF, 32'h0000_0000, i[1:0]);
            check_mux4way32(32'h0000_0000, 32'h0000_0000, 32'h0000_0000, 32'hFFFF_FFFF, i[1:0]);
        end

        // Walking 1s across all 32 bit positions on each channel
        for (i = 0; i < 32; i = i + 1) begin
            check_mux4way32((32'h0000_0001 << i), 32'h0, 32'h0, 32'h0, 2'b00);
            check_mux4way32(32'h0, (32'h0000_0001 << i), 32'h0, 32'h0, 2'b01);
            check_mux4way32(32'h0, 32'h0, (32'h0000_0001 << i), 32'h0, 2'b10);
            check_mux4way32(32'h0, 32'h0, 32'h0, (32'h0000_0001 << i), 2'b11);
        end

        // Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_mux4way32($random, $random, $random, $random, i[1:0]);
        end

        $display("PASS: All mux4way32_gate test cases passed!");
        $finish(0);
    end
endmodule