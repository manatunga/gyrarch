module tb_pc32;

    reg         clk;
    reg         rst;
    reg         load;
    reg  [31:0] in;
    wire [31:0] out;

    integer i;

    pc32 uut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .in(in),
        .out(out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_cycle(
        input        val_rst,
        input        val_load,
        input [31:0] val_in,
        input [31:0] expected_out
    );
        begin
            rst  = val_rst;
            load = val_load;
            in   = val_in;
            @(posedge clk);
            #1;
            if (out !== expected_out) begin
                $display("FAIL [pc32] at Time %0t: rst=%b, load=%b, in=%h | expected=%h | got=%h",
                         $time, rst, load, in, expected_out, out);
                $finish(1);
            end
        end
    endtask

    initial begin
        rst  = 1'b1;
        load = 1'b0;
        in   = 32'h0000_0000;

        // 1. Synchronous reset sets PC to 0x0000_0000 (even if load=1 and in!=0)
        check_cycle(1'b1, 1'b1, 32'hDEAD_BEEF, 32'h0000_0000);

        // 2. Sequential +4 stepping across multiple cycles
        check_cycle(1'b0, 1'b0, 32'h0000_0000, 32'h0000_0004);
        check_cycle(1'b0, 1'b0, 32'h0000_0000, 32'h0000_0008);
        check_cycle(1'b0, 1'b0, 32'h0000_0000, 32'h0000_000C);

        // 3. Jump / taken branch (load=1) loads target address 0x0000_1000
        check_cycle(1'b0, 1'b1, 32'h0000_1000, 32'h0000_1000);

        // 4. Resume sequential +4 stepping from new jumped address
        check_cycle(1'b0, 1'b0, 32'h0000_0000, 32'h0000_1004);
        check_cycle(1'b0, 1'b0, 32'h0000_0000, 32'h0000_1008);

        // 5. Back-to-back jumps (JAL / JALR sequence)
        check_cycle(1'b0, 1'b1, 32'h0000_0200, 32'h0000_0200);
        check_cycle(1'b0, 1'b1, 32'h0000_0400, 32'h0000_0400);

        // 6. Mid-execution reset returns PC back to 0x0000_0000
        check_cycle(1'b1, 1'b0, 32'h0000_0000, 32'h0000_0000);
        check_cycle(1'b0, 1'b0, 32'h0000_0000, 32'h0000_0004);

        $display("PASS: All pc32 test cases passed!");
        $finish(0);
    end
endmodule