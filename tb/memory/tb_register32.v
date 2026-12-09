module tb_register32;

    reg         clk;
    reg  [31:0] in;
    reg         load;
    wire [31:0] out;

    integer i;
    reg [31:0] held_val;

    register32 uut (
        .clk(clk),
        .in(in),
        .load(load),
        .out(out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_cycle(
        input [31:0] val_in,
        input        val_load,
        input [31:0] expected_out
    );
        begin
            in   = val_in;
            load = val_load;
            @(posedge clk);
            #1;
            if (out !== expected_out) begin
                $display("FAIL [register32] at Time %0t: in=%h, load=%b | expected=%h | got=%h",
                         $time, in, load, expected_out, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        in   = 32'h0000_0000;
        load = 1'b0;

        // 1. Load 0x0000_0000
        check_cycle(32'h0000_0000, 1'b1, 32'h0000_0000);

        // 2. Hold 0 while in changes (load=0) -> out MUST remain 0
        check_cycle(32'hFFFF_FFFF, 1'b0, 32'h0000_0000);
        check_cycle(32'h1234_5678, 1'b0, 32'h0000_0000);

        // 3. Load 0xDEAD_BEEF (load=1) -> out updates on posedge
        check_cycle(32'hDEAD_BEEF, 1'b1, 32'hDEAD_BEEF);

        // 4. Hold 0xDEAD_BEEF across multiple cycles (load=0)
        check_cycle(32'h0000_0000, 1'b0, 32'hDEAD_BEEF);
        check_cycle(32'hCAFE_BABE, 1'b0, 32'hDEAD_BEEF);

        // 5. Walking 1s across all 32 bits (verifies no swapped or stuck bit lanes)
        for (i = 0; i < 32; i = i + 1) begin
            held_val = (32'h0000_0001 << i);
            check_cycle(held_val, 1'b1, held_val);
            check_cycle(~held_val, 1'b0, held_val); // Verify hold on every bit position
        end

        // 6. Random load/hold cycles
        for (i = 0; i < 200; i = i + 1) begin
            held_val = $random;
            check_cycle(held_val, 1'b1, held_val);
            check_cycle($random, 1'b0, held_val);
        end

        $display("PASS: All register32 test cases passed!");
        $finish(0);
    end
endmodule