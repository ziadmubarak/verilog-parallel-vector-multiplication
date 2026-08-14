`timescale 1ns / 1ps

module tb_accumulator;

    reg clk, rst, enable;
    reg [18:0] tree_out;
    wire [25:0] result;
    wire done;

    accumulator uut (
        .clk(clk),
        .rst(rst),
        .clear(1'b0),
        .enable(enable),
        .tree_out(tree_out),
        .result(result),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer expected_total;
    integer i;

    initial begin
        rst      = 0;
        enable   = 0;
        tree_out = 0;

        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 1 - all zero inputs
        // feed 128 cycles of zero, expect result = 0
        expected_total = 0;
        enable = 1;
        tree_out = 19'd0;

        repeat(128) begin
            @(posedge clk); #1;
        end

        // read result before dropping enable
        if (result == 26'd0)
            $display("PASS test 1: all zeros, result = %0d", result);
        else
            $display("FAIL test 1: result = %0d, expected 0", result);

        enable = 0;
        @(posedge clk); #1;

        // reset for next test
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 2 - constant input each cycle
        // accumulates a value of 8 for 128 cycles, expected result = 1024
        enable   = 1;
        tree_out = 19'd8;

        repeat(128) begin
            @(posedge clk); #1;
        end

        // read result before dropping enable
        if (result == 26'd1024)
            $display("PASS test 2: constant input, result = %0d", result);
        else
            $display("FAIL test 2: result = %0d, expected 1024", result);

        enable = 0;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 3 - worst case maximum input every cycle
        // 520200 is the worst case max possible adder tree output (8 x 65025)
        // expected result = 128 x 520200 = 66585600
        // this directly validates 26-bit accumulator width from bit-width analysis
        enable   = 1;
        tree_out = 19'd520200;

        repeat(128) begin
            @(posedge clk); #1;
        end

        // read result before dropping enable
        if (result == 26'd66585600)
            $display("PASS test 3: worst case, result = %0d", result);
        else
            $display("FAIL test 3: result = %0d, expected 66585600", result);

        enable = 0;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 4 - checks that the done signal activates at correct cycle
        // done must assert after 128 cycles
        enable   = 1;
        tree_out = 19'd100;

        // count cycles until done asserts
        i = 0;
        while (done == 0) begin
            @(posedge clk); #1;
            i = i + 1;
        end

        enable = 0;

        if (i == 128)
            $display("PASS test 4: done asserted after %0d cycles", i);
        else
            $display("FAIL test 4: done asserted after %0d cycles, expected 128", i);

        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 5 - tests accumulator still functions with varying inputs
        // incrementing inputs so 1, 2, 3... 128 across 128 cycles
        // expected result = 8256
        enable = 1;
        expected_total = 0;

        for (i = 1; i <= 128; i = i + 1) begin
            tree_out = i;
            expected_total = expected_total + i;
            @(posedge clk); #1;
        end

        // read result before dropping enable
        if (result == expected_total)
            $display("PASS test 5: incrementing inputs, result = %0d", result);
        else
            $display("FAIL test 5: result = %0d, expected %0d",
                      result, expected_total);

        enable = 0;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;

        // test 6 - checking that reset clears accumulator correctly
        // run for 64 cycles then reset
        enable   = 1;
        tree_out = 19'd500;

        repeat(64) begin
            @(posedge clk); #1;
        end

        // resets mid way through
        rst = 0;
        @(posedge clk); #1;
        rst = 1;
        enable = 0;
        @(posedge clk); #1;

        if (result == 26'd0)
            $display("PASS test 6: reset clears accumulator, result = %0d", result);
        else
            $display("FAIL test 6: result = %0d, expected 0 after reset", result);

        $display("Accumulator Testbench Complete!");
        $finish;
    end

endmodule