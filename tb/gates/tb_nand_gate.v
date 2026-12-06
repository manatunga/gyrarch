module tb_nand_gate;

    reg a;
    reg b;
    wire out;

    nand_gate uut (
        .a(a),
        .b(b),
        .out(out)
    );

    initial begin
        $monitor("Time: %0t | a=%b, b=%b | out=%b", $time, a, b, out);

        // Test case 1: a=0, b=0
        a = 0; b = 0; #10;
        assert(out === 1) else $fatal(1, "Test case 1 FAIL: a=0, b=0, expected out=1, got out=%b", out);

        // Test case 2: a=0, b=1
        a = 0; b = 1; #10;
        assert(out === 1) else $fatal(1, "Test case 2 FAIL: a=0, b=1, expected out=1, got out=%b", out);

        // Test case 3: a=1, b=0
        a = 1; b = 0; #10;
        assert(out === 1) else $fatal(1, "Test case 3 FAIL: a=1, b=0, expected out=1, got out=%b", out);

        // Test case 4: a=1, b=1
        a = 1; b = 1; #10;
        assert(out === 0) else $fatal(1, "Test case 4 FAIL: a=1, b=1, expected out=0, got out=%b", out);

        $display("PASS: All nand_gate test cases passed!");

        $finish(0);
    end
endmodule