`timescale 1ns / 1ps

module tb_multiplier;

    reg [7:0] a_in, b_in;
    reg clk, rst, start;

    wire [15:0] out;
    wire finish;

    multiplier_8x8 uut (
        .a_in(a_in),
        .b_in(b_in),
        .clk(clk),
        .rst(rst),
        .start(start),
        .out(out),
        .finish(finish)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task run_test;
        input [7:0] a, b;
        input [15:0] expected;
        input [63:0] test_num;
        begin
            a_in  = a;
            b_in  = b;
            start = 0;
            @(posedge clk); #1;

            start = 1;

            while (finish == 0) begin
                @(posedge clk); #1;
            end

            if (out == expected)
                $display("PASS test %0d: %0d x %0d = %0d", test_num, a, b, out);
            else
                $display("FAIL test %0d: %0d x %0d = %0d, expected %0d",
                          test_num, a, b, out, expected);

            start = 0;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        rst   = 0;
        start = 0;
        a_in  = 0;
        b_in  = 0;

        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 1 - basic functionality
        // 3 x 4 = 12
        run_test(8'd3, 8'd4, 16'd12, 1);

        // test 2 - edge case with 0
        // 0 x 255 = 0
        run_test(8'd0, 8'd255, 16'd0, 2);

        // test 3 - worst case maximum inputs
        // 255 x 255 = 65025
        run_test(8'd255, 8'd255, 16'd65025, 3);

        // test 4 - powers of two to test that the multiplier shifts correctly
        // 16 x 16 = 256
        run_test(8'd16, 8'd16, 16'd256, 4);

        // test 5 - asymmetric inputs
        // 200 x 3 = 600
        run_test(8'd200, 8'd3, 16'd600, 5);

        // test 6
        // 128 x 128 = 16384
        run_test(8'd128, 8'd128, 16'd16384, 6);

        $display("Multiplier Testbench Complete!");
        $finish;
    end

endmodule
