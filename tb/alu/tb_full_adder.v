module tb_full_adder;

    reg  a, b, c;
    wire sum, carry;

    full_adder uut (
        .a(a),
        .b(b),
        .c(c),
        .sum(sum),
        .carry(carry)
    );

    task check_full_adder(
        input val_a,
        input val_b,
        input val_c,
        input expected_sum,
        input expected_carry
    );
        begin
            a = val_a;
            b = val_b;
            c = val_c;
            #10;
            if ({carry, sum} !== {expected_carry, expected_sum}) begin
                $display("FAIL [full_adder] at Time %0t: a=%b, b=%b, c=%b | expected={carry:%b, sum:%b} | got={carry:%b, sum:%b}",
                         $time, a, b, c, expected_carry, expected_sum, carry, sum);
                $finish(1);
            end
        end
    endtask

    initial begin
        check_full_adder(1'b0, 1'b0, 1'b0, 1'b0, 1'b0); // 0+0+0 = 0, carry 0
        check_full_adder(1'b0, 1'b0, 1'b1, 1'b1, 1'b0); // 0+0+1 = 1, carry 0
        check_full_adder(1'b0, 1'b1, 1'b0, 1'b1, 1'b0); // 0+1+0 = 1, carry 0
        check_full_adder(1'b0, 1'b1, 1'b1, 1'b0, 1'b1); // 0+1+1 = 0, carry 1
        check_full_adder(1'b1, 1'b0, 1'b0, 1'b1, 1'b0); // 1+0+0 = 1, carry 0
        check_full_adder(1'b1, 1'b0, 1'b1, 1'b0, 1'b1); // 1+0+1 = 0, carry 1
        check_full_adder(1'b1, 1'b1, 1'b0, 1'b0, 1'b1); // 1+1+0 = 0, carry 1
        check_full_adder(1'b1, 1'b1, 1'b1, 1'b1, 1'b1); // 1+1+1 = 1, carry 1

        $display("PASS: All full_adder test cases passed!");
        $finish(0);
    end
endmodule