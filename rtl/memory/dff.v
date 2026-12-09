// File: rtl/memory/dff.v
// Description: The Data Flip Flop module in Verilog. Stores a single
//              bit and copies the input to the output only at an
//              active clock edge.
module dff(
    input wire clk,
    input wire d,
    output reg q
);
    always_ff @(posedge clk) begin
        q <= d;
    end
endmodule