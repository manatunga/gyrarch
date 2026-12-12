// File: rtl/soc/dmem.v
// Description: The external Data Memory (RAM) module in Verilog. Stores data
//              during program execution, allowing both reading and writing of
//              its contents. Takes in 1-bit clock signal, a 1-bit write-enable
//              signal, 32-bit word-aligned byte address and store word from the
//              CPU, a 4-bit byte-lane mask from the CPU. In return, it outputs
//              a 32-bit read word from it back to the CPU.
module dmem(
    input wire clk,
    input wire we,
    input wire [31:0] addr,
    input wire [31:0] wdata,
    input wire [3:0] wstrb,
    output wire [31:0] rdata
);
    reg [31:0] mem [0:4095];

    integer i;
    initial begin
        for (i = 0; i < 4096; i = i + 1) begin
            mem[i] = 32'b0;
        end
    end

    assign rdata = mem[addr[13:2]];

    always_ff @(posedge clk) begin
        if (we) begin
            if (wstrb[0]) begin
                mem[addr[13:2]][7:0] <= wdata[7:0];
            end

            if (wstrb[1]) begin
                mem[addr[13:2]][15:8] <= wdata[15:8];
            end

            if (wstrb[2]) begin
                mem[addr[13:2]][23:16] <= wdata[23:16];
            end

            if (wstrb[3]) begin
                mem[addr[13:2]][31:24] <= wdata[31:24];
            end
        end
    end
endmodule