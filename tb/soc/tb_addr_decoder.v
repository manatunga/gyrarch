module tb_addr_decoder;

    reg  [31:0] addr;
    reg  [3:0]  wstrb;
    reg  [31:0] ram_rdata;
    reg  [31:0] mmio_rdata;
    wire        ram_we;
    wire        mmio_we;
    wire [31:0] cpu_rdata;

    addr_decoder uut (
        .addr(addr),
        .wstrb(wstrb),
        .ram_rdata(ram_rdata),
        .mmio_rdata(mmio_rdata),
        .ram_we(ram_we),
        .mmio_we(mmio_we),
        .cpu_rdata(cpu_rdata)
    );

    task check_dec(
        input [31:0] val_addr,
        input [3:0]  val_wstrb,
        input        exp_ram_we,
        input        exp_mmio_we,
        input [31:0] exp_rdata
    );
        begin
            addr  = val_addr;
            wstrb = val_wstrb;
            #10;
            if (ram_we !== exp_ram_we || mmio_we !== exp_mmio_we || cpu_rdata !== exp_rdata) begin
                $display("FAIL [addr_decoder] at Time %0t: addr=%h, wstrb=%b | exp={ram_we:%b, mmio_we:%b, rdata:%h} | got={ram_we:%b, mmio_we:%b, rdata:%h}",
                         $time, addr, wstrb, exp_ram_we, exp_mmio_we, exp_rdata, ram_we, mmio_we, cpu_rdata);
                $finish(1);
            end
        end
    endtask

    initial begin
        ram_rdata  = 32'hAAAA_1111;
        mmio_rdata = 32'hBBBB_2222;

        // 1. RAM address range (0x0000_0000 .. 0x0000_3FFC) - Read & Write
        check_dec(32'h0000_0000, 4'b0000, 1'b0, 1'b0, 32'hAAAA_1111); // RAM Read
        check_dec(32'h0000_0000, 4'b1111, 1'b1, 1'b0, 32'hAAAA_1111); // RAM SW
        check_dec(32'h0000_3FFC, 4'b0001, 1'b1, 1'b0, 32'hAAAA_1111); // Top of 16KB RAM SB

        // 2. Just outside 16KB RAM (0x0000_4000) -> neither RAM nor MMIO enabled
        check_dec(32'h0000_4000, 4'b1111, 1'b0, 1'b0, 32'hAAAA_1111);

        // 3. MMIO address range (0x1000_0000 .. 0x1FFF_FFFC) - Read & Write
        check_dec(32'h1000_0000, 4'b0000, 1'b0, 1'b0, 32'hBBBB_2222); // MMIO Read
        check_dec(32'h1000_0000, 4'b1111, 1'b0, 1'b1, 32'hBBBB_2222); // MMIO SW
        check_dec(32'h1000_0004, 4'b0100, 1'b0, 1'b1, 32'hBBBB_2222); // MMIO SB

        // 4. Unmapped upper address (0x2000_0000) -> no writes allowed
        check_dec(32'h2000_0000, 4'b1111, 1'b0, 1'b0, 32'hAAAA_1111);

        $display("PASS: All addr_decoder test cases passed!");
        $finish(0);
    end
endmodule
