// File: rtl/core/branch_unit.v
// Description: The Branch Unit module in Verilog. It is responsible for
//              determining whether a branch should be taken based on the
//              comparison of two input values and the branch type specified
//              by the funct3 signal. It takes in two 32-bit input values, a
//              3-bit funct3 signal, and outputs a 1-bit branch decision.
module branch_unit(
    input wire [31:0] a,
    input wire [31:0]b,
    input wire [2:0] funct3,
    input wire is_branch,
    output wire take_branch
);
    wire [31:0] is_eq_xor;
    wire is_not_eq;
    wire is_eq;

    xor32_gate eq_xor32 (
        .a(a),
        .b(b),
        .out(is_eq_xor)
    );

    or32way_gate eq_or32way (
        .in(is_eq_xor),
        .out(is_not_eq)
    );

    not_gate eq_final (
        .in(is_not_eq),
        .out(is_eq)
    );

    wire [31:0] not_b;
    wire [31:0] diff;
    wire is_not_ltu;
    wire is_ltu;

    not32_gate b_inv (
        .in(b),
        .out(not_b)
    );

    add32 a_sub_b (
        .a(a),
        .b(not_b),
        .cin(1'b1),
        .sum(diff),
        .cout(is_not_ltu)
    );

    not_gate ltu_final (
        .in(is_not_ltu),
        .out(is_ltu)
    );

    wire lt_sel;
    wire is_lt;
    wire is_not_lt;

    xor_gate lt_xor (
        .a(a[31]),
        .b(b[31]),
        .out(lt_sel)
    );

    mux_gate lt_final (
        .a(diff[31]),
        .b(a[31]),
        .sel(lt_sel),
        .out(is_lt)
    );

    not_gate not_lt (
        .in(is_lt),
        .out(is_not_lt)
    );

    wire cond_met;

    mux8way_gate branch_cond (
        .a(is_eq),
        .b(is_not_eq),
        .c(1'b0),
        .d(1'b0),
        .e(is_lt),
        .f(is_not_lt),
        .g(is_ltu),
        .h(is_not_ltu),
        .sel(funct3),
        .out(cond_met)
    );

    and_gate branch_final (
        .a(cond_met),
        .b(is_branch),
        .out(take_branch)
    );
endmodule