module tb_cpu32;

    reg         clk;
    reg         rst;
    wire [31:0] imem_addr;
    reg  [31:0] inst;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire [3:0]  dmem_wstrb;
    reg  [31:0] dmem_rdata;

    // Simulated Instruction ROM (64 words) and Data RAM (64 words)
    reg [31:0] rom [0:63];
    reg [31:0] ram [0:63];

    integer i;

    cpu32 uut (
        .clk(clk),
        .rst(rst),
        .inst(inst),
        .dmem_rdata(dmem_rdata),
        .imem_addr(imem_addr),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_wstrb(dmem_wstrb)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Asynchronous ROM & RAM read ports
    always @(*) begin
        inst       = rom[imem_addr[7:2]];
        dmem_rdata = ram[dmem_addr[7:2]];
    end

    // Synchronous byte-masked RAM write port
    always @(posedge clk) begin
        if (dmem_wstrb[0]) ram[dmem_addr[7:2]][7:0]   <= dmem_wdata[7:0];
        if (dmem_wstrb[1]) ram[dmem_addr[7:2]][15:8]  <= dmem_wdata[15:8];
        if (dmem_wstrb[2]) ram[dmem_addr[7:2]][23:16] <= dmem_wdata[23:16];
        if (dmem_wstrb[3]) ram[dmem_addr[7:2]][31:24] <= dmem_wdata[31:24];
    end

    initial begin
        // Clear ROM and RAM
        for (i = 0; i < 64; i = i + 1) begin
            rom[i] = 32'h0000_0013; // NOP (addi x0, x0, 0)
            ram[i] = 32'h0000_0000;
        end

        // --- RV32I Test Program ---
        // 0x00: addi x1, x0, 10        -> x1 = 10
        rom[0]  = 32'h00A0_0093;
        // 0x04: addi x2, x0, 25        -> x2 = 25
        rom[1]  = 32'h0190_0113;
        // 0x08: add  x3, x1, x2        -> x3 = 35 (0x23)
        rom[2]  = 32'h0020_81B3;
        // 0x0C: sub  x4, x2, x1        -> x4 = 15 (0x0F)
        rom[3]  = 32'h4011_0233;
        // 0x10: lui  x5, 0x12345       -> x5 = 0x12345000
        rom[4]  = 32'h1234_52B7;
        // 0x14: sw   x3, 0(x0)         -> RAM[0] = 35
        rom[5]  = 32'h0030_2023;
        // 0x18: addi x6, x0, -128      -> x6 = 0xFFFFFF80 (byte 0x80)
        rom[6]  = 32'hF800_0313;
        // 0x1C: sb   x6, 2(x0)         -> RAM[0] becomes 0x0080_0023
        rom[7]  = 32'h0060_0123;
        // 0x20: lb   x7, 2(x0)         -> x7 = 0xFFFF_FF80 (sign-extended)
        rom[8]  = 32'h0020_0383;
        // 0x24: lbu  x8, 2(x0)         -> x8 = 0x0000_0080 (zero-extended)
        rom[9]  = 32'h0020_4403;
        // 0x28: blt  x1, x2, +8        -> taken! jumps to 0x30 (skips 0x2C)
        rom[10] = 32'h0020_C463;
        // 0x2C: addi x9, x0, 99        -> SKIPPED if branch works
        rom[11] = 32'h0630_0493;
        // 0x30: jal  x10, +8           -> x10 = 0x34 (return addr), jumps to 0x38
        rom[12] = 32'h0080_056F;
        // 0x34: beq  x0, x0, 0         -> DONE (infinite self-loop at 0x34)
        rom[13] = 32'h0000_0063;
        // 0x38: addi x9, x0, 42        -> subroutine sets x9 = 42
        rom[14] = 32'h02A0_0493;
        // 0x3C: jalr x0, 0(x10)        -> returns to 0x34
        rom[15] = 32'h0005_0067;

        // Hold reset for 1 cycle
        rst = 1'b1;
        @(posedge clk);
        #1;
        rst = 1'b0;

        // Run for 25 clock cycles (enough to finish program and settle in 0x34 loop)
        repeat (25) @(posedge clk);
        #1;

        // Verify final architectural state
        if (imem_addr !== 32'h0000_0034) begin
            $display("FAIL [cpu32]: Expected PC=0x34, got PC=%h", imem_addr);
            $finish(1);
        end
        if (ram[0] !== 32'h0080_0023) begin
            $display("FAIL [cpu32]: Expected RAM[0]=0x00800023, got %h", ram[0]);
            $finish(1);
        end
        if (uut.cpu_regfile.reg_out[3]  !== 32'd35 ||
            uut.cpu_regfile.reg_out[4]  !== 32'd15 ||
            uut.cpu_regfile.reg_out[5]  !== 32'h1234_5000 ||
            uut.cpu_regfile.reg_out[7]  !== 32'hFFFF_FF80 ||
            uut.cpu_regfile.reg_out[8]  !== 32'h0000_0080 ||
            uut.cpu_regfile.reg_out[9]  !== 32'd42 ||
            uut.cpu_regfile.reg_out[10] !== 32'h0000_0034) begin
            $display("FAIL [cpu32]: Register mismatch! x3=%d, x4=%d, x5=%h, x7=%h, x8=%h, x9=%d, x10=%h",
                     uut.cpu_regfile.reg_out[3], uut.cpu_regfile.reg_out[4],
                     uut.cpu_regfile.reg_out[5], uut.cpu_regfile.reg_out[7],
                     uut.cpu_regfile.reg_out[8], uut.cpu_regfile.reg_out[9],
                     uut.cpu_regfile.reg_out[10]);
            $finish(1);
        end

        $display("PASS: All cpu32 RV32I integration tests passed!");
        $finish(0);
    end
endmodule
