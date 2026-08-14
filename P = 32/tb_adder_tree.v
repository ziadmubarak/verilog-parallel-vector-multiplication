`timescale 1ns / 1ps

module tb_adder_tree;

    // 8 product inputs, each 16 bits
    reg [15:0] product0, product1, product2, product3;
    reg [15:0] product4, product5, product6, product7;

    // final level of adder tree is 19 bits
    wire [18:0] tree_out;

    adder_tree uut (
        .product0(product0),
        .product1(product1),
        .product2(product2),
        .product3(product3),
        .product4(product4),
        .product5(product5),
        .product6(product6),
        .product7(product7),
        .tree_out(tree_out)
    );

    task run_test;
        input [15:0] p0, p1, p2, p3, p4, p5, p6, p7;
        input [18:0] expected;
        input [63:0] test_num;
        begin
            product0 = p0; product1 = p1;
            product2 = p2; product3 = p3;
            product4 = p4; product5 = p5;
            product6 = p6; product7 = p7;

            #10;

            if (tree_out == expected)
                $display("PASS test %0d: tree_out = %0d", test_num, tree_out);
            else
                $display("FAIL test %0d: tree_out = %0d, expected %0d",
                          test_num, tree_out, expected);
        end
    endtask

    initial begin

        // test 1 - basic functionality test with all zeros
        run_test(0, 0, 0, 0, 0, 0, 0, 0, 19'd0, 1);

        // test 2 - basic addition with all ones
        // verifies all 8 inputs are correctly summed
        run_test(1, 1, 1, 1, 1, 1, 1, 1, 19'd8, 2);

        // test 3 - worst case maximum inputs
        // 65025 is worst case result of 255 x 255 which is the worst case input
        // 65025 x 8 = 520200
        run_test(
            16'd65025, 16'd65025, 16'd65025, 16'd65025,
            16'd65025, 16'd65025, 16'd65025, 16'd65025,
            19'd520200, 3
        );

        // test 4 - alternating maxc inputs
        run_test(
            16'd65025, 16'd0, 16'd65025, 16'd0,
            16'd65025, 16'd0, 16'd65025, 16'd0,
            19'd260100, 4
        );

        // test 5 - random hand picked values
        // manual calculation - 100+200+300+400+500+600+700+800 = 3600
        run_test(
            16'd100, 16'd200, 16'd300, 16'd400,
            16'd500, 16'd600, 16'd700, 16'd800,
            19'd3600, 5
        );

        $display("Adder Tree Testbench Complete!");
        $finish;
    end

endmodule
