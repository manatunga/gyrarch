// File: rtl/alu/alu32.v
// Description: The RV32I ALU module in Verilog. Combines arithmatic and logic circuits,
//              performs parallel calculations, and returns the selected output, along
//              with the relevant flags accordingly.
module alu32(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [3:0] alu_op,
    output wire [31:0] out,
    output wire zero
);
    wire not_op2;
    wire and_op;
    wire is_sub;

    not_gate not_for_op2 (
        .in(alu_op[2]),
        .out(not_op2)
    );

    and_gate and_for_notop2_op1 (
        .a(not_op2),
        .b(alu_op[1]),
        .out(and_op)
    );

    or_gate or_for_andop_op3 (
        .a(alu_op[3]),
        .b(and_op),
        .out(is_sub)
    );

    wire [31:0] not_b;
    wire [31:0] b_in;
    
    not32_gate invert_b (
        .in(b),
        .out(not_b)
    );

    mux32_gate which_b (
        .a(b),
        .b(not_b),
        .sel(is_sub),
        .out(b_in)
    );

    wire [31:0] add_sub_out;
    wire cout;

    add32 adder (
        .a(a),
        .b(b_in),
        .cin(is_sub),
        .sum(add_sub_out),
        .cout(cout)
    );

    wire [31:0] shift_out;

    barrel_shift32 shifter (
        .in(a),
        .shamt(b[4:0]),
        .mode({alu_op[2], alu_op[3]}),
        .out(shift_out)
    );

    wire [31:0] xor32_out;
    wire [31:0] or32_out;
    wire [31:0] and32_out;

    xor32_gate my_xor32 (
        .a(a),
        .b(b),
        .out(xor32_out)
    );

    or32_gate my_or32 (
        .a(a),
        .b(b),
        .out(or32_out)
    );

    and32_gate my_and32 (
        .a(a),
        .b(b),
        .out(and32_out)
    );

    wire sltu_bit;

    not_gate sltu_check (
        .in(cout),
        .out(sltu_bit)
    );

    wire temp_slt;
    wire slt_bit;

    xor_gate slt_temp (
        .a(a[31]),
        .b(b[31]),
        .out(temp_slt)
    );

    mux_gate slt_check (
        .a(add_sub_out[31]),
        .b(a[31]),
        .sel(temp_slt),
        .out(slt_bit)
    );

    wire [31:0] alu_out;

    mux8way32_gate alu_final (
        .a(add_sub_out),
        .b(shift_out),
        .c({31'b0, slt_bit}),
        .d({31'b0, sltu_bit}),
        .e(xor32_out),
        .f(shift_out),
        .g(or32_out),
        .h(and32_out),
        .sel(alu_op[2:0]),
        .out(alu_out)
    );

    wire temp_zero;

    or32way_gate zero_temp (
        .in(alu_out),
        .out(temp_zero)
    );

    not_gate zero_check (
        .in(temp_zero),
        .out(zero)
    );

    assign out = alu_out;
endmodule