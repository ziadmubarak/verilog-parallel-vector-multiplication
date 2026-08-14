`timescale 1ns / 1ps

module adder_tree(
    input  [15:0] product0,  product1,  product2,  product3,
    input  [15:0] product4,  product5,  product6,  product7,
    input  [15:0] product8,  product9,  product10, product11,
    input  [15:0] product12, product13, product14, product15,
    output [19:0] tree_out
);

    // 4 level binary adder tree for P=16
    // Highest Tree level bit width will be 20
    // Worst case input: 16 x 65025 = 1,040,400 fits in 20 bits

    // Level 1: 16 x 16-bit to 8 x 17-bit
    wire [16:0] sum_level_1_0, sum_level_1_1, sum_level_1_2, sum_level_1_3;
    wire [16:0] sum_level_1_4, sum_level_1_5, sum_level_1_6, sum_level_1_7;
    assign sum_level_1_0 = {1'b0, product0}  + {1'b0, product1};
    assign sum_level_1_1 = {1'b0, product2}  + {1'b0, product3};
    assign sum_level_1_2 = {1'b0, product4}  + {1'b0, product5};
    assign sum_level_1_3 = {1'b0, product6}  + {1'b0, product7};
    assign sum_level_1_4 = {1'b0, product8}  + {1'b0, product9};
    assign sum_level_1_5 = {1'b0, product10} + {1'b0, product11};
    assign sum_level_1_6 = {1'b0, product12} + {1'b0, product13};
    assign sum_level_1_7 = {1'b0, product14} + {1'b0, product15};

    // Level 2: 8 x 17-bit to 4 x 18-bit
    wire [17:0] sum_level_2_0, sum_level_2_1, sum_level_2_2, sum_level_2_3;
    assign sum_level_2_0 = {1'b0, sum_level_1_0} + {1'b0, sum_level_1_1};
    assign sum_level_2_1 = {1'b0, sum_level_1_2} + {1'b0, sum_level_1_3};
    assign sum_level_2_2 = {1'b0, sum_level_1_4} + {1'b0, sum_level_1_5};
    assign sum_level_2_3 = {1'b0, sum_level_1_6} + {1'b0, sum_level_1_7};

    // Level 3: 4 x 18-bit to 2 x 19-bit
    wire [18:0] sum_level_3_0, sum_level_3_1;
    assign sum_level_3_0 = {1'b0, sum_level_2_0} + {1'b0, sum_level_2_1};
    assign sum_level_3_1 = {1'b0, sum_level_2_2} + {1'b0, sum_level_2_3};

    // Level 4: 2 x 19-bit -> 1 x 20-bit
    assign tree_out = {1'b0, sum_level_3_0} + {1'b0, sum_level_3_1};

endmodule