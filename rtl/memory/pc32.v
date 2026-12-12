// File: rtl/memory/pc32.v
// Description: The Program Counter module in Verilog. It is responsible for
//              holding the 32-bit address of its current instruction, and advances,
//              jumps or resets based on its given control inputs. Takes in a 1-bit
//              clock signal, 1-bit sync reset input, 1-bit load input, and a 32-bit 
//              target instruction address. In turn, it returns the current 32-bit
//              instruction address.
module pc32(
    input wire clk,
    input wire rst,
    input wire load,
    input wire [31:0] in,
    output wire [31:0] out,
    output wire [31:0] pc_plus_4
);
    wire [31:0] inc4_out;
    wire unused_cout;

    add32 pc_inc (
        .a(out),
        .b(32'd4),
        .cin(1'b0),
        .sum(inc4_out),
        .cout(unused_cout)
    );

    assign pc_plus_4 = inc4_out;

    wire [31:0] next_pc;

    mux32_gate next (
        .a(inc4_out),
        .b(in),
        .sel(load),
        .out(next_pc)
    );

    reg32 pc_reg (
        .clk(clk),
        .rst(rst),
        .in(next_pc),
        .load(1'b1),
        .out(out)
    );
endmodule