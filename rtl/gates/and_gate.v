module and_gate(
    input wire a,
    input wire b,
    output wire out
);
    module nand_gate(
        .a(a),
        .b(b),
        .out(temp_out)
    );
    endmodule

    assign out = ~(temp_out);
endmodule