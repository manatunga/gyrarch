// File: rtl/alu/half_adder.v
// Description: A Half-Adder module in Verilog. Takes in 2 single-bit inputs,
//              performs addition and returns 2 single-bit outputs: sum and carry.
module half_adder(
    input wire a,
    input wire b,
    output wire sum,
    output wire carry
);
    xor_gate my_xor (
        .a(a),
        .b(b),
        .out(sum)
    );

    and_gate my_and (
        .a(a),
        .b(b),
        .out(carry)
    );
endmodule