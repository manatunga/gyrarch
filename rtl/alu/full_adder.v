// File: rtl/alu/full_adder.v
// Description: A Full-Adder module in Verilog. Takes in 3 single-bit inputs,
//              performs addition and returns 2 single-bit outputs: sum and carry.
module full_adder(
    input wire a,
    input wire b,
    input wire c,
    output wire sum,
    output wire carry
);
    wire temp_sum;
    wire carry1;
    wire carry2;

    half_adder half_adder1 (
        .a(a),
        .b(b),
        .sum(temp_sum),
        .carry(carry1)
    );

    half_adder half_adder2 (
        .a(temp_sum),
        .b(c),
        .sum(sum),
        .carry(carry2)
    );
    
    or_gate my_or (
        .a(carry1),
        .b(carry2),
        .out(carry)
    );
endmodule