// File: rtl/soc/imem.v
// Description: The external Instruction Memory (ROM) module in Verilog. Stores
//              machine code from a compiled program/executable until needed for 
//              processing. Takes in a 32-bit address from the CPI as input (to
//              retrieve the corresponding instruction) and returns the relevant
//              32-bit instruction as output back to the CPU.
module imem #(parameter INIT_FILE = "") (
    input wire [31:0] addr,
    output wire [31:0] inst
);
    reg [31:0] mem [0:4095];

    assign inst = mem[addr[13:2]];
    
    integer i;
    initial begin
        for (i = 0; i < 4096; i = i + 1) begin
            mem[i] = 32'h0000_0013;
        end

        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, mem);
        end
    end
endmodule