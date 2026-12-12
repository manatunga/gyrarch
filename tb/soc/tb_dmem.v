module tb_dmem;

    reg         clk;
    reg         we;
    reg  [31:0] addr;
    reg  [31:0] wdata;
    reg  [3:0]  wstrb;
    wire [31:0] rdata;

    integer i;

    dmem uut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .wdata(wdata),
        .wstrb(wstrb),
        .rdata(rdata)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task write_mem(
        input        val_we,
        input [31:0] val_addr,
        input [31:0] val_wdata,
        input [3:0]  val_wstrb
    );
        begin
            we    = val_we;
            addr  = val_addr;
            wdata = val_wdata;
            wstrb = val_wstrb;
            @(posedge clk);
            #1;
            we    = 1'b0;
            wstrb = 4'b0000;
        end
    endtask

    initial begin
        we    = 1'b0;
        addr  = 32'd0;
        wdata = 32'd0;
        wstrb = 4'b0000;
        #1;

        // 1. Verify all 4096 words initialize to 0
        for (i = 0; i < 4096; i = i + 1) begin
            addr = (i << 2);
            #1;
            if (rdata !== 32'd0) begin
                $display("FAIL [dmem init] at word %0d: expected 0, got %h", i, rdata);
                $finish(1);
            end
        end

        // 2. Full 32-bit word write (SW) at addr 0x0000
        write_mem(1'b1, 32'h0000_0000, 32'h1122_3344, 4'b1111);
        if (rdata !== 32'h1122_3344) begin
            $display("FAIL [dmem SW]: expected 11223344, got %h", rdata);
            $finish(1);
        end

        // 3. Individual byte writes (SB) into each lane without clobbering neighbors
        write_mem(1'b1, 32'h0000_0000, 32'hAAAA_AAAA, 4'b0001); // -> 1122_33AA
        if (rdata !== 32'h1122_33AA) begin $display("FAIL [dmem SB lane 0]: got %h", rdata); $finish(1); end

        write_mem(1'b1, 32'h0000_0000, 32'hBBBB_BBBB, 4'b0010); // -> 1122_BBAA
        if (rdata !== 32'h1122_BBAA) begin $display("FAIL [dmem SB lane 1]: got %h", rdata); $finish(1); end

        write_mem(1'b1, 32'h0000_0000, 32'hCCCC_CCCC, 4'b0100); // -> 11CC_BBAA
        if (rdata !== 32'h11CC_BBAA) begin $display("FAIL [dmem SB lane 2]: got %h", rdata); $finish(1); end

        write_mem(1'b1, 32'h0000_0000, 32'hDDDD_DDDD, 4'b1000); // -> DDCC_BBAA
        if (rdata !== 32'hDDCC_BBAA) begin $display("FAIL [dmem SB lane 3]: got %h", rdata); $finish(1); end

        // 4. Half-word writes (SH)
        write_mem(1'b1, 32'h0000_0004, 32'h1234_5678, 4'b0011); // -> 0000_5678
        if (rdata !== 32'h0000_5678) begin $display("FAIL [dmem SH low]: got %h", rdata); $finish(1); end

        write_mem(1'b1, 32'h0000_0004, 32'hDEAD_BEEF, 4'b1100); // -> DEAD_5678
        if (rdata !== 32'hDEAD_5678) begin $display("FAIL [dmem SH high]: got %h", rdata); $finish(1); end

        // 5. Top word of 16KB RAM (0x3FFC) & we=0 write protection
        write_mem(1'b1, 32'h0000_3FFC, 32'hCAFE_BABE, 4'b1111);
        if (rdata !== 32'hCAFE_BABE) begin $display("FAIL [dmem top word]: got %h", rdata); $finish(1); end

        write_mem(1'b0, 32'h0000_3FFC, 32'h0000_0000, 4'b1111); // we=0 must block write!
        if (rdata !== 32'hCAFE_BABE) begin $display("FAIL [dmem we=0 protection]: got %h", rdata); $finish(1); end

        $display("PASS: All dmem test cases passed!");
        $finish(0);
    end
endmodule