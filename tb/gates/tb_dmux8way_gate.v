module tb_dmux8way_gate;

    reg        in;
    reg  [2:0] sel;
    wire       a, b, c, d, e, f, g, h;

    dmux8way_gate uut (
        .in(in),
        .sel(sel),
        .a(a), .b(b), .c(c), .d(d),
        .e(e), .f(f), .g(g), .h(h)
    );

    task check_dmux8way(
        input       val_in,
        input [2:0] val_sel,
        input [7:0] expected_abcdefgh // {a, b, c, d, e, f, g, h}
    );
        begin
            in  = val_in;
            sel = val_sel;
            #10;
            if ({a, b, c, d, e, f, g, h} !== expected_abcdefgh) begin
                $display("FAIL [dmux8way_gate] at Time %0t: in=%b | sel=%b | expected=%b | got=%b",
                         $time, in, sel, expected_abcdefgh, {a, b, c, d, e, f, g, h});
                $finish(1);
            end
        end
    endtask

    initial begin
        // in = 0 (all outputs must remain 0 regardless of sel)
        check_dmux8way(1'b0, 3'b000, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b001, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b010, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b011, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b100, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b101, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b110, 8'b0000_0000);
        check_dmux8way(1'b0, 3'b111, 8'b0000_0000);

        // in = 1 (routed to a..h depending on sel)
        check_dmux8way(1'b1, 3'b000, 8'b1000_0000);
        check_dmux8way(1'b1, 3'b001, 8'b0100_0000);
        check_dmux8way(1'b1, 3'b010, 8'b0010_0000);
        check_dmux8way(1'b1, 3'b011, 8'b0001_0000);
        check_dmux8way(1'b1, 3'b100, 8'b0000_1000);
        check_dmux8way(1'b1, 3'b101, 8'b0000_0100);
        check_dmux8way(1'b1, 3'b110, 8'b0000_0010);
        check_dmux8way(1'b1, 3'b111, 8'b0000_0001);

        $display("PASS: All dmux8way_gate test cases passed!");
        $finish(0);
    end

endmodule