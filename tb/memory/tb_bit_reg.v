module tb_bit_reg;

    reg  clk;
    reg  rst;
    reg  in;
    reg  load;
    wire out;

    bit_reg uut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .load(load),
        .out(out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_cycle(
        input val_rst,
        input val_in,
        input val_load,
        input expected_out
    );
        begin
            rst  = val_rst;
            in   = val_in;
            load = val_load;
            @(posedge clk);
            #1;
            if (out !== expected_out) begin
                $display("FAIL [bit_reg] at Time %0t: rst=%b, in=%b, load=%b | expected out=%b | got out=%b",
                         $time, rst, in, load, expected_out, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        rst  = 1'b1;
        in   = 1'b0;
        load = 1'b0;

        // 1. Synchronous reset clears out to 0 even when load=0 and in=1
        check_cycle(1'b1, 1'b1, 1'b0, 1'b0);

        // 2. Load 1 when rst=0 -> out becomes 1
        check_cycle(1'b0, 1'b1, 1'b1, 1'b1);

        // 3. Hold 1 while in=0, load=0, rst=0 -> out stays 1
        check_cycle(1'b0, 1'b0, 1'b0, 1'b1);

        // 4. Reset overrides held 1 AND incoming in=1, load=1 -> out becomes 0
        check_cycle(1'b1, 1'b1, 1'b1, 1'b0);

        // 5. After reset drops, out stays 0 while load=0
        check_cycle(1'b0, 1'b1, 1'b0, 1'b0);

        // 6. Load 1 again -> out becomes 1
        check_cycle(1'b0, 1'b1, 1'b1, 1'b1);

        $display("PASS: All bit_reg test cases passed!");
        $finish(0);
    end
endmodule