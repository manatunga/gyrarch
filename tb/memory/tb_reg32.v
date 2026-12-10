module tb_reg32;

    reg         clk;
    reg         rst;
    reg  [31:0] in;
    reg         load;
    wire [31:0] out;

    integer i;
    reg [31:0] held_val;

    reg32 uut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .load(load),
        .out(out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_cycle(
        input        val_rst,
        input [31:0] val_in,
        input        val_load,
        input [31:0] expected_out
    );
        begin
            rst  = val_rst;
            in   = val_in;
            load = val_load;
            @(posedge clk);
            #1;
            if (out !== expected_out) begin
                $display("FAIL [reg32] at Time %0t: rst=%b, in=%h, load=%b | expected=%h | got=%h",
                         $time, rst, in, load, expected_out, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        rst  = 1'b1;
        in   = 32'h0000_0000;
        load = 1'b0;

        // 1. Synchronous reset initializes out to 0
        check_cycle(1'b1, 32'hFFFF_FFFF, 1'b0, 32'h0000_0000);

        // 2. Hold 0 while in changes (rst=0, load=0)
        check_cycle(1'b0, 32'hFFFF_FFFF, 1'b0, 32'h0000_0000);

        // 3. Load 0xDEAD_BEEF (rst=0, load=1)
        check_cycle(1'b0, 32'hDEAD_BEEF, 1'b1, 32'hDEAD_BEEF);

        // 4. Hold 0xDEAD_BEEF (rst=0, load=0)
        check_cycle(1'b0, 32'hCAFE_BABE, 1'b0, 32'hDEAD_BEEF);

        // 5. Synchronous reset clears register to 0 even when load=1 and in!=0
        check_cycle(1'b1, 32'hFFFF_FFFF, 1'b1, 32'h0000_0000);

        // 6. Walking 1s across all 32 bits
        for (i = 0; i < 32; i = i + 1) begin
            held_val = (32'h0000_0001 << i);
            check_cycle(1'b0, held_val, 1'b1, held_val);
            check_cycle(1'b0, ~held_val, 1'b0, held_val);
        end

        // 7. Random load/hold/reset cycles
        for (i = 0; i < 200; i = i + 1) begin
            held_val = $random;
            check_cycle(1'b0, held_val, 1'b1, held_val);
            check_cycle(1'b0, $random, 1'b0, held_val);
        end

        $display("PASS: All reg32 test cases passed!");
        $finish(0);
    end
endmodule