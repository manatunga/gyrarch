// File: rtl/memory/bit_reg.v
// Description: A 1-bit loadable Register module in Verilog. Takes in a
//              single-bit clock signal, input and load, and outputs either
//              the previous out if load stays low (0) or is overwritten with
//              the new input if load stays high (1).
module bit_reg(
    input wire clk,
    input wire in,
    input wire load,
    output wire out
);
    wire mux_out;

    mux_gate my_mux (
        .a(out),
        .b(in),
        .sel(load),
        .out(mux_out)
    );

    dff my_dff (
        .clk(clk),
        .d(mux_out),
        .q(out)
    );
endmodule