module tb_bit_reg;

    reg  clk;
    reg  in;
    reg  load;
    wire out;

    bit_reg uut (
        .clk(clk),
        .in(in),
        .load(load),
        .out(out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_cycle(
        input val_in,
        input val_load,
        input expected_out
    );
        begin
            in   = val_in;
            load = val_load;
            @(posedge clk);
            #1;
            if (out !== expected_out) begin
                $display("FAIL [bit_reg] at Time %0t: in=%b, load=%b | expected out=%b | got out=%b",
                         $time, in, load, expected_out, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        in   = 1'b0;
        load = 1'b0;

        // 1. Load 0 -> out becomes 0
        check_cycle(1'b0, 1'b1, 1'b0);

        // 2. Hold 0 while in=1 (load=0) -> out MUST stay 0
        check_cycle(1'b1, 1'b0, 1'b0);
        check_cycle(1'b1, 1'b0, 1'b0);

        // 3. Load 1 (load=1) -> out becomes 1
        check_cycle(1'b1, 1'b1, 1'b1);

        // 4. Hold 1 while in=0 (load=0) -> out MUST stay 1 across multiple cycles
        check_cycle(1'b0, 1'b0, 1'b1);
        check_cycle(1'b0, 1'b0, 1'b1);

        // 5. Load 0 again (load=1) -> out becomes 0
        check_cycle(1'b0, 1'b1, 1'b0);

        $display("PASS: All bit_reg test cases passed!");
        $finish(0);
    end
endmodule