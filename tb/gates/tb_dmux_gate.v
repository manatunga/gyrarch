module tb_dmux_gate;

    reg in;
    reg sel;
    wire a;
    wire b;

    dmux_gate uut (
        .in(in),
        .sel(sel),
        .a(a),
        .b(b)
    );

    initial begin
        $monitor("Time: %0t | in=%b, sel=%b | a=%b, b=%b", $time, in, sel, a, b);

        // Test case 1: in=0, sel=0
        in = 0; sel = 0; #10;
        assert(a === 0 && b === 0) else $fatal(1, "Test case 1 FAIL: in=0, sel=0, expected a=0 b=0, got a=%b b=%b", a, b);

        // Test case 2: in=0, sel=1
        in = 0; sel = 1; #10;
        assert(a === 0 && b === 0) else $fatal(1, "Test case 2 FAIL: in=0, sel=1, expected a=0 b=0, got a=%b b=%b", a, b);

        // Test case 3: in=1, sel=0
        in = 1; sel = 0; #10;
        assert(a === 1 && b === 0) else $fatal(1, "Test case 3 FAIL: in=1, sel=0, expected a=1 b=0, got a=%b b=%b", a, b);

        // Test case 4: in=1, sel=1
        in = 1; sel = 1; #10;
        assert(a === 0 && b === 1) else $fatal(1, "Test case 4 FAIL: in=1, sel=1, expected a=0 b=1, got a=%b b=%b", a, b);

        $display("PASS: All dmux_gate test cases passed!");

        $finish(0);
    end
endmodule