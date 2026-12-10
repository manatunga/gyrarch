module tb_regfile32;

    reg         clk;
    reg         rst;
    reg         we;
    reg  [4:0]  rs1;
    reg  [4:0]  rs2;
    reg  [4:0]  rd;
    reg  [31:0] wd;
    wire [31:0] rd1;
    wire [31:0] rd2;

    integer i;
    reg [31:0] expected_val;

    regfile32 uut (
        .clk(clk),
        .rst(rst),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_reads(
        input [4:0]  addr1,
        input [4:0]  addr2,
        input [31:0] exp1,
        input [31:0] exp2
    );
        begin
            rs1 = addr1;
            rs2 = addr2;
            #1; // Asynchronous read propagation
            if (rd1 !== exp1 || rd2 !== exp2) begin
                $display("FAIL [regfile32] at Time %0t: rs1=x%0d (exp=%h, got=%h) | rs2=x%0d (exp=%h, got=%h)",
                         $time, addr1, exp1, rd1, addr2, exp2, rd2);
                $finish(1);
            end
        end
    endtask

    initial begin
        rst = 1'b1;
        we  = 1'b0;
        rs1 = 5'd0;
        rs2 = 5'd0;
        rd  = 5'd0;
        wd  = 32'd0;

        // 1. Synchronous reset clears all registers x0..x31 to 0
        @(posedge clk);
        #1;
        rst = 1'b0;
        for (i = 0; i < 32; i = i + 1) begin
            check_reads(i[4:0], 5'd31 - i[4:0], 32'd0, 32'd0);
        end

        // 2. Attempt to write to x0 (we=1, rd=0) -> x0 MUST remain 0
        we = 1'b1;
        rd = 5'd0;
        wd = 32'hDEAD_BEEF;
        @(posedge clk);
        #1;
        we = 1'b0;
        check_reads(5'd0, 5'd0, 32'd0, 32'd0);

        // 3. Write unique recognizable values to x1..x31
        for (i = 1; i < 32; i = i + 1) begin
            we = 1'b1;
            rd = i[4:0];
            wd = 32'hA500_0000 + i;
            @(posedge clk);
            #1;
        end
        we = 1'b0;

        // 4. Verify all 32 registers simultaneously via dual read ports (x0=0, x1..x31=unique)
        for (i = 0; i < 32; i = i + 1) begin
            expected_val = (i == 0) ? 32'd0 : (32'hA500_0000 + i);
            check_reads(i[4:0], i[4:0], expected_val, expected_val);
        end

        // 5. Verify we=0 blocks writes even when rd and wd are active
        we = 1'b0;
        rd = 5'd5;
        wd = 32'h1234_5678;
        @(posedge clk);
        #1;
        check_reads(5'd5, 5'd10, 32'hA500_0005, 32'hA500_000A);

        // 6. Verify synchronous reset wipes all populated registers back to 0
        rst = 1'b1;
        @(posedge clk);
        #1;
        rst = 1'b0;
        for (i = 0; i < 32; i = i + 1) begin
            check_reads(i[4:0], 5'd0, 32'd0, 32'd0);
        end

        $display("PASS: All regfile32 test cases passed!");
        $finish(0);
    end
endmodule