module tb_dmux4way_gate;

    reg        in;
    reg  [1:0] sel;
    wire       a;
    wire       b;
    wire       c;
    wire       d;

    dmux4way_gate uut (
        .in(in),
        .sel(sel),
        .a(a),
        .b(b),
        .c(c),
        .d(d)
    );

    task check_dmux4way(
        input       val_in,
        input [1:0] val_sel,
        input [3:0] expected_abcd // {a, b, c, d}
    );
        begin
            in  = val_in;
            sel = val_sel;
            #10;
            if ({a, b, c, d} !== expected_abcd) begin
                $display("FAIL [dmux4way_gate] at Time %0t: in=%b | sel=%b | expected={a:%b, b:%b, c:%b, d:%b} | got={a:%b, b:%b, c:%b, d:%b}",
                         $time, in, sel,
                         expected_abcd[3], expected_abcd[2], expected_abcd[1], expected_abcd[0],
                         a, b, c, d);
                $finish(1);
            end
        end
    endtask

    initial begin
        // in = 0 (all outputs must remain 0 regardless of sel)
        check_dmux4way(1'b0, 2'b00, 4'b0000);
        check_dmux4way(1'b0, 2'b01, 4'b0000);
        check_dmux4way(1'b0, 2'b10, 4'b0000);
        check_dmux4way(1'b0, 2'b11, 4'b0000);

        // in = 1 (routed to a, b, c, or d depending on sel)
        check_dmux4way(1'b1, 2'b00, 4'b1000);
        check_dmux4way(1'b1, 2'b01, 4'b0100);
        check_dmux4way(1'b1, 2'b10, 4'b0010);
        check_dmux4way(1'b1, 2'b11, 4'b0001);

        $display("PASS: All dmux4way_gate test cases passed!");
        $finish(0);
    end
endmodule