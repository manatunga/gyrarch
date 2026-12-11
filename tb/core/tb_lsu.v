module tb_lsu;

    reg  [31:0] addr;
    reg  [31:0] wdata_in;
    reg  [31:0] rdata_in;
    reg  [2:0]  funct3;
    reg         mem_write;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire [31:0] load_data;
    wire [3:0]  dmem_wstrb;

    localparam F3_BYTE   = 3'b000; // LB / SB
    localparam F3_HALF   = 3'b001; // LH / SH
    localparam F3_WORD   = 3'b010; // LW / SW
    localparam F3_BYTE_U = 3'b100; // LBU
    localparam F3_HALF_U = 3'b101; // LHU

    lsu uut (
        .addr(addr),
        .wdata_in(wdata_in),
        .rdata_in(rdata_in),
        .funct3(funct3),
        .mem_write(mem_write),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .load_data(load_data),
        .dmem_wstrb(dmem_wstrb)
    );

    task check_store(
        input [31:0] val_addr,
        input [31:0] val_wdata,
        input [2:0]  val_f3,
        input        val_we,
        input [31:0] exp_addr,
        input [31:0] exp_wdata,
        input [3:0]  exp_wstrb
    );
        begin
            addr      = val_addr;
            wdata_in  = val_wdata;
            rdata_in  = 32'h0000_0000;
            funct3    = val_f3;
            mem_write = val_we;
            #10;
            if (dmem_addr !== exp_addr || dmem_wdata !== exp_wdata || dmem_wstrb !== exp_wstrb) begin
                $display("FAIL [lsu store] at Time %0t: addr=%h, f3=%b, we=%b | exp={addr:%h, wdata:%h, wstrb:%b} | got={addr:%h, wdata:%h, wstrb:%b}",
                         $time, addr, funct3, mem_write, exp_addr, exp_wdata, exp_wstrb, dmem_addr, dmem_wdata, dmem_wstrb);
                $finish(1);
            end
        end
    endtask

    task check_load(
        input [31:0] val_addr,
        input [31:0] val_rdata,
        input [2:0]  val_f3,
        input [31:0] exp_load
    );
        begin
            addr      = val_addr;
            wdata_in  = 32'h0000_0000;
            rdata_in  = val_rdata;
            funct3    = val_f3;
            mem_write = 1'b0;
            #10;
            if (load_data !== exp_load || dmem_wstrb !== 4'b0000) begin
                $display("FAIL [lsu load] at Time %0t: addr=%h, f3=%b, rdata=%h | exp_load=%h, wstrb=0000 | got_load=%h, wstrb=%b",
                         $time, addr, funct3, rdata_in, exp_load, load_data, dmem_wstrb);
                $finish(1);
            end
        end
    endtask

    initial begin
        // 1. Store Byte (SB) across all 4 byte offsets (0..3)
        check_store(32'h0000_1000, 32'h1234_56AB, F3_BYTE, 1'b1, 32'h0000_1000, 32'hABAB_ABAB, 4'b0001);
        check_store(32'h0000_1001, 32'h1234_56AB, F3_BYTE, 1'b1, 32'h0000_1000, 32'hABAB_ABAB, 4'b0010);
        check_store(32'h0000_1002, 32'h1234_56AB, F3_BYTE, 1'b1, 32'h0000_1000, 32'hABAB_ABAB, 4'b0100);
        check_store(32'h0000_1003, 32'h1234_56AB, F3_BYTE, 1'b1, 32'h0000_1000, 32'hABAB_ABAB, 4'b1000);

        // 2. Store Half-word (SH) across lower and upper halves
        check_store(32'h0000_2000, 32'hDEAD_BEEF, F3_HALF, 1'b1, 32'h0000_2000, 32'hBEEF_BEEF, 4'b0011);
        check_store(32'h0000_2002, 32'hDEAD_BEEF, F3_HALF, 1'b1, 32'h0000_2000, 32'hBEEF_BEEF, 4'b1100);

        // 3. Store Word (SW) & mem_write = 0 gating
        check_store(32'h0000_3000, 32'hCAFE_BABE, F3_WORD, 1'b1, 32'h0000_3000, 32'hCAFE_BABE, 4'b1111);
        check_store(32'h0000_3000, 32'hCAFE_BABE, F3_WORD, 1'b0, 32'h0000_3000, 32'hCAFE_BABE, 4'b0000);

        // 4. Load Byte Signed (LB) vs Unsigned (LBU) across all 4 lanes
        // Word = 0x80_7F_FF_01 (Byte3=0x80 [-128], Byte2=0x7F [+127], Byte1=0xFF [-1], Byte0=0x01 [+1])
        check_load(32'h0000_4000, 32'h807F_FF01, F3_BYTE,   32'h0000_0001);
        check_load(32'h0000_4001, 32'h807F_FF01, F3_BYTE,   32'hFFFF_FFFF);
        check_load(32'h0000_4002, 32'h807F_FF01, F3_BYTE,   32'h0000_007F);
        check_load(32'h0000_4003, 32'h807F_FF01, F3_BYTE,   32'hFFFF_FF80);

        check_load(32'h0000_4001, 32'h807F_FF01, F3_BYTE_U, 32'h0000_00FF);
        check_load(32'h0000_4003, 32'h807F_FF01, F3_BYTE_U, 32'h0000_0080);

        // 5. Load Half-word Signed (LH) vs Unsigned (LHU)
        // Word = 0x8123_7456 (Upper=0x8123 [negative], Lower=0x7456 [positive])
        check_load(32'h0000_5000, 32'h8123_7456, F3_HALF,   32'h0000_7456);
        check_load(32'h0000_5002, 32'h8123_7456, F3_HALF,   32'hFFFF_8123);
        check_load(32'h0000_5002, 32'h8123_7456, F3_HALF_U, 32'h0000_8123);

        // 6. Load Word (LW)
        check_load(32'h0000_6000, 32'hDEAD_BEEF, F3_WORD,   32'hDEAD_BEEF);

        $display("PASS: All lsu test cases passed!");
        $finish(0);
    end
endmodule
