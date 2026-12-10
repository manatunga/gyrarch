// File: rtl/memory/bit_reg.v
// Description: A 1-bit loadable Register module in Verilog. Takes in a 1-bit
//              clock signal, input and load, and outputs either the previous
//              out if load stays low (0) or is overwritten with the new input
//              if load stays high (1).
module bit_reg(
    input wire clk,
    input wire rst,
    input wire in,
    input wire load,
    output wire out
);
    wire mux1_out;
    wire mux2_out;

    mux_gate mux_which (
        .a(out),
        .b(in),
        .sel(load),
        .out(mux1_out)
    );

    mux_gate mux_rst (
        .a(mux1_out),
        .b(1'b0),
        .sel(rst),
        .out(mux2_out)
    );

    dff my_dff (
        .clk(clk),
        .d(mux2_out),
        .q(out)
    );
endmodule