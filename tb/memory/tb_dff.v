module tb_dff;

    reg  clk;
    reg  d;
    wire q;

    dff uut (
        .clk(clk),
        .d(d),
        .q(q)
    );

    // 10-unit clock period (toggles every 5 time units)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        d = 1'b0;

        // Wait for first rising edge at t=5 -> q should capture 0
        @(posedge clk);
        #1;
        if (q !== 1'b0) begin
            $display("FAIL [dff] at Time %0t: expected q=0, got q=%b", $time, q);
            $finish(1);
        end

        // Change d to 1 between clock edges (at t=6) -> q MUST stay 0 until next posedge at t=15
        d = 1'b1;
        #2; // t=8 (before negedge at t=10)
        if (q !== 1'b0) begin
            $display("FAIL [dff] at Time %0t: q changed before posedge! got q=%b", $time, q);
            $finish(1);
        end

        #4; // t=12 (just after negedge at t=10) -> q MUST still stay 0
        if (q !== 1'b0) begin
            $display("FAIL [dff] at Time %0t: q changed on negedge! got q=%b", $time, q);
            $finish(1);
        end

        // Wait for rising edge at t=15 -> q should now capture 1
        @(posedge clk);
        #1;
        if (q !== 1'b1) begin
            $display("FAIL [dff] at Time %0t: expected q=1 after posedge, got q=%b", $time, q);
            $finish(1);
        end

        // Change d back to 0 -> verify q holds 1 until next posedge
        d = 1'b0;
        #2;
        if (q !== 1'b1) begin
            $display("FAIL [dff] at Time %0t: q dropped before posedge! got q=%b", $time, q);
            $finish(1);
        end

        @(posedge clk);
        #1;
        if (q !== 1'b0) begin
            $display("FAIL [dff] at Time %0t: expected q=0 after posedge, got q=%b", $time, q);
            $finish(1);
        end

        $display("PASS: All dff test cases passed!");
        $finish(0);
    end
endmodule