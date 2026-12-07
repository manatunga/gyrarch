module tb_mux_gate;

    reg a;
    reg b;
    reg sel;
    wire out;

    mux_gate uut (
        .a(a),
        .b(b),
        .sel(sel),
        .out(out)
    );

    initial begin
        $monitor("Time: %0t | a=%b, b=%b, sel=%b | out=%b", $time, a, b, sel, out);

        // Test case 1: a=0, b=0, sel=0
        a = 0; b = 0; sel = 0; #10;
        assert(out === 0) else $fatal(1, "Test case 1 FAIL: a=0, b=0, sel=0, expected out=0, got out=%b", out);

        // Test case 2: a=0, b=1, sel=0
        a = 0; b = 1; sel = 0; #10;
        assert(out === 0) else $fatal(1, "Test case 2 FAIL: a=0, b=1, sel=0, expected out=0, got out=%b", out);

        // Test case 3: a=1, b=0, sel=0
        a = 1; b = 0; sel = 0; #10;
        assert(out === 1) else $fatal(1, "Test case 3 FAIL: a=1, b=0, sel=0, expected out=1, got out=%b", out);

        // Test case 4: a=1, b=1, sel=0
        a = 1; b = 1; sel = 0; #10;
        assert(out === 1) else $fatal(1, "Test case 4 FAIL: a=1, b=1, sel=0, expected out=1, got out=%b", out);

        // Test case 5: a=0, b=0, sel=1
        a = 0; b = 0; sel = 1; #10;
        assert(out === 0) else $fatal(1, "Test case 5 FAIL: a=0, b=0, sel=1, expected out=0, got out=%b", out);

        // Test case 6: a=0, b=1, sel=1
        a = 0; b = 1; sel = 1; #10;
        assert(out === 1) else $fatal(1, "Test case 6 FAIL: a=0, b=1, sel=1, expected out=1, got out=%b", out);

        // Test case 7: a=1, b=0, sel=1
        a = 1; b = 0; sel = 1; #10;
        assert(out === 0) else $fatal(1, "Test case 7 FAIL: a=1, b=0, sel=1, expected out=0, got out=%b", out);

        // Test case 8: a=1, b=1, sel=1
        a = 1; b = 1; sel = 1; #10;
        assert(out === 1) else $fatal(1, "Test case 8 FAIL: a=1, b=1, sel=1, expected out=1, got out=%b", out);

        $display("PASS: All mux_gate test cases passed!");

        $finish(0);
    end
endmodule