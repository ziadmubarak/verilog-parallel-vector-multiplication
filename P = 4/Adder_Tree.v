`timescale 1ns / 1ps

module adder_tree(
    input  [15:0] product0, product1, product2, product3,
    output [17:0] tree_out
);

    // 2-level combinational binary adder tree for P=4.
    // Bit-width growth:
    // Max Tree Level is 17 bits
    //
    // Worst case input: 4 x 65025 = 260,100 fits in 18 bits.

    // Level 1: 4 x 16-bit -> 2 x 17-bit
    wire [16:0] sum_level_1_0, sum_level_1_1;
    assign sum_level_1_0 = {1'b0, product0} + {1'b0, product1};
    assign sum_level_1_1 = {1'b0, product2} + {1'b0, product3};

    // Level 2: 2 x 17-bit -> 1 x 18-bit
    assign tree_out = {1'b0, sum_level_1_0} + {1'b0, sum_level_1_1};

endmodule