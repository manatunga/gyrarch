module tb_inc32;

    reg  [31:0] in;
    wire [31:0] out;

    integer i;

    inc32 uut (
        .in(in),
        .out(out)
    );

    task check_inc32(input [31:0] val_in);
        reg [31:0] expected;
        begin
            in = val_in;
            expected = val_in + 32'd1;
            #10;
            if (out !== expected) begin
                $display("FAIL [inc32] at Time %0t: in=%h | expected=%h | got=%h",
                         $time, in, expected, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        // Basic & boundary cases
        check_inc32(32'h0000_0000); // 0 -> 1
        check_inc32(32'h0000_0001); // 1 -> 2
        check_inc32(32'hFFFF_FFFF); // -1 -> 0 (full 32-bit carry ripple)
        check_inc32(32'h7FFF_FFFF); // Signed max -> 0x80000000
        check_inc32(32'h0000_FFFF); // Lower 16-bit ripple -> 0x00010000

        // Walking 1s & ripple boundaries (2^i - 1)
        for (i = 0; i < 32; i = i + 1) begin
            check_inc32(32'h0000_0001 << i);
            check_inc32((32'h0000_0001 << i) - 32'd1);
        end

        // Constrained random vectors
        for (i = 0; i < 1000; i = i + 1) begin
            check_inc32($random);
        end

        $display("PASS: All inc32 test cases passed!");
        $finish(0);
    end
endmodule