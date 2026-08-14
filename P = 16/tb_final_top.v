`timescale 1ns / 1ps
// tb_final_top
module tb_final_top;
    reg clk, rst, start, sw;
    wire [15:0] led;
    parallel_vector_system_top uut (
        .clk(clk), 
        .rst(rst), 
        .start(start),
        .sw(sw), 
        .led(led)
    );
    initial clk = 0;
    always #5 clk = ~clk;
    integer i;
    reg [25:0] expected;
    integer pass_count = 0;
    integer fail_count = 0;
    task load_vectors_constant;
        input [7:0] a_val;
        input [7:0] b_val;
        integer k;
        begin
            for (k = 0; k < 1024; k = k + 1) begin
                uut.vec_a[k] = a_val;
                uut.vec_b[k] = b_val;
            end
        end
    endtask
    task run_dot_product;
        input [25:0] expected_result;
        input [63:0] test_num;
        begin
            @(negedge clk);
            start = 1;
            @(posedge clk); #1;
            start = 0;
            repeat(2000) begin @(posedge clk); #1; end
            if (uut.result == expected_result) begin
                $display("Result: %0d --> PASS", uut.result);
                pass_count = pass_count + 1;
            end else begin
                $display("Result: %0d --> FAIL", uut.result);
                fail_count = fail_count + 1;
            end
            rst = 0;
            @(posedge clk); #1;
            rst = 1;
            @(posedge clk); #1;
        end
    endtask
    initial begin
        $display("TESTBENCH FOR PARALLEL_VECTOR_SYSTEM_TOP");
        $display("Verification of the P=16 INT8 dot-product");
        i = 0;
        expected = 0;
        rst   = 0;
        start = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        $display("");
        $display("Test 1: All ones - sum of 1024 ones");
        $display("Inputs: vec_a = vec_b = [1, 1, ..., 1]");
        $display("Expected: 1024");
        load_vectors_constant(8'd1, 8'd1);
        run_dot_product(26'd1024, 1);
        $display("");
        $display("Test 2: All zeros - minimum input edge case");
        $display("Inputs: vec_a = vec_b = [0, 0, ..., 0]");
        $display("Expected: 0");
        load_vectors_constant(8'd0, 8'd0);
        run_dot_product(26'd0, 2);
        $display("");
        $display("Test 3: Worst case max - validates 26-bit accumulator width");
        $display("Inputs: vec_a = vec_b = [255, 255, ..., 255]");
        $display("Expected: 66585600");
        load_vectors_constant(8'd255, 8'd255);
        run_dot_product(26'd66585600, 3);
        $display("");
        $display("Test 4: Incrementing values - varying bit patterns");
        $display("Inputs: vec_a = [0,1,2,...,255, repeating], vec_b = [1,1,...,1]");
        expected = 0;
        for (i = 0; i < 1024; i = i + 1) begin
            uut.vec_a[i] = i % 256;
            uut.vec_b[i] = 8'd1;
            expected = expected + (i % 256);
        end
        $display("Expected: %0d", expected);
        run_dot_product(expected, 4);
        $display("");
        $display("Test 5: Random vectors - hardware vs software golden reference");
        $display("Inputs: vec_a and vec_b filled with $random values");
        expected = 0;
        for (i = 0; i < 1024; i = i + 1) begin
            uut.vec_a[i] = $random;
            uut.vec_b[i] = $random;
            expected = expected + (uut.vec_a[i] * uut.vec_b[i]);
        end
        $display("Expected: %0d", expected);
        run_dot_product(expected, 5);
        $display("");
        $display("FINAL TOP TESTBENCH COMPLETE");
        $display("Passed: %0d / 5", pass_count);
        $display("Failed: %0d / 5", fail_count);
        $finish;
    end
endmodule