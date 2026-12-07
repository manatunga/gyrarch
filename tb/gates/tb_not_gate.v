module tb_not_gate;

    reg in;
    wire out;

    not_gate uut (
        .in(in),
        .out(out)
    );

    initial begin
        $monitor("Time: %0t | in=%b | out=%b", $time, in, out);

        // Test case 1: a=0
        in = 0; #10;
        assert(out === 1) else $fatal(1, "Test case 1 FAIL: in=0, expected out=1, got out=%b", out);

        // Test case 2: a=1
        in = 1; #10;
        assert(out === 0) else $fatal(1, "Test case 2 FAIL: in=1, expected out=0, got out=%b", out);

        $display("PASS: All not_gate test cases passed!");

        $finish(0);
    end
endmodule