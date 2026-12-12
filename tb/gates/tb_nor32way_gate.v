module tb_nor32way_gate;

    reg  [31:0] in;
    wire        out;

    integer i;

    nor32way_gate uut (
        .in(in),
        .out(out)
    );

    initial begin
        // 1. All zeros -> MUST output 1
        in = 32'h0000_0000;
        #10;
        if (out !== 1'b1) begin
            $display("FAIL [nor32way_gate]: expected 1 for all zeros, got %b", out);
            $finish(1);
        end

        // 2. Walking 1s across all 32 bits -> MUST output 0 for every single bit
        for (i = 0; i < 32; i = i + 1) begin
            in = (32'h0000_0001 << i);
            #10;
            if (out !== 1'b0) begin
                $display("FAIL [nor32way_gate]: expected 0 for bit %0d high (in=%h), got %b", i, in, out);
                $finish(1);
            end
        end

        // 3. All ones -> MUST output 0
        in = 32'hFFFF_FFFF;
        #10;
        if (out !== 1'b0) begin
            $display("FAIL [nor32way_gate]: expected 0 for all ones, got %b", out);
            $finish(1);
        end

        $display("PASS: All nor32way_gate test cases passed!");
        $finish(0);
    end
endmodule