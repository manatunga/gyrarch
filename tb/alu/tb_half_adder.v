module tb_half_adder;

    reg  a, b;
    wire sum, carry;

    half_adder uut (
        .a(a),
        .b(b),
        .sum(sum),
        .carry(carry)
    );

    task check_half_adder(
        input val_a,
        input val_b,
        input expected_sum,
        input expected_carry
    );
        begin
            a = val_a;
            b = val_b;
            #10;
            if ({carry, sum} !== {expected_carry, expected_sum}) begin
                $display("FAIL [half_adder] at Time %0t: a=%b, b=%b | expected={carry:%b, sum:%b} | got={carry:%b, sum:%b}",
                         $time, a, b, expected_carry, expected_sum, carry, sum);
                $finish(1);
            end
        end
    endtask

    initial begin
        check_half_adder(1'b0, 1'b0, 1'b0, 1'b0); // 0 + 0 = 0, carry 0
        check_half_adder(1'b0, 1'b1, 1'b1, 1'b0); // 0 + 1 = 1, carry 0
        check_half_adder(1'b1, 1'b0, 1'b1, 1'b0); // 1 + 0 = 1, carry 0
        check_half_adder(1'b1, 1'b1, 1'b0, 1'b1); // 1 + 1 = 0, carry 1

        $display("PASS: All half_adder test cases passed!");
        $finish(0);
    end
endmodule