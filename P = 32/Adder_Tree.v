`timescale 1ns / 1ps

module adder_tree(
    input  [15:0] product0,  product1,  product2,  product3,
    input  [15:0] product4,  product5,  product6,  product7,
    input  [15:0] product8,  product9,  product10, product11,
    input  [15:0] product12, product13, product14, product15,
    input  [15:0] product16, product17, product18, product19,
    input  [15:0] product20, product21, product22, product23,
    input  [15:0] product24, product25, product26, product27,
    input  [15:0] product28, product29, product30, product31,
    output [20:0] tree_out
);

    // 5-level combinational binary adder tree for P=32.
    // Bit-width growth:
    //  Max Tree Level Bit 21
    //
    // Worst case input: 32 x 65025 = 2,080,800 fits in 21 bits.

    // Level 1: 32 x 16-bit -> 16 x 17-bit
    wire [16:0] s1_0,  s1_1,  s1_2,  s1_3,  s1_4,  s1_5,  s1_6,  s1_7;
    wire [16:0] s1_8,  s1_9,  s1_10, s1_11, s1_12, s1_13, s1_14, s1_15;
    assign s1_0  = {1'b0, product0}  + {1'b0, product1};
    assign s1_1  = {1'b0, product2}  + {1'b0, product3};
    assign s1_2  = {1'b0, product4}  + {1'b0, product5};
    assign s1_3  = {1'b0, product6}  + {1'b0, product7};
    assign s1_4  = {1'b0, product8}  + {1'b0, product9};
    assign s1_5  = {1'b0, product10} + {1'b0, product11};
    assign s1_6  = {1'b0, product12} + {1'b0, product13};
    assign s1_7  = {1'b0, product14} + {1'b0, product15};
    assign s1_8  = {1'b0, product16} + {1'b0, product17};
    assign s1_9  = {1'b0, product18} + {1'b0, product19};
    assign s1_10 = {1'b0, product20} + {1'b0, product21};
    assign s1_11 = {1'b0, product22} + {1'b0, product23};
    assign s1_12 = {1'b0, product24} + {1'b0, product25};
    assign s1_13 = {1'b0, product26} + {1'b0, product27};
    assign s1_14 = {1'b0, product28} + {1'b0, product29};
    assign s1_15 = {1'b0, product30} + {1'b0, product31};

    // Level 2: 16 x 17-bit -> 8 x 18-bit
    wire [17:0] s2_0, s2_1, s2_2, s2_3, s2_4, s2_5, s2_6, s2_7;
    assign s2_0 = {1'b0, s1_0}  + {1'b0, s1_1};
    assign s2_1 = {1'b0, s1_2}  + {1'b0, s1_3};
    assign s2_2 = {1'b0, s1_4}  + {1'b0, s1_5};
    assign s2_3 = {1'b0, s1_6}  + {1'b0, s1_7};
    assign s2_4 = {1'b0, s1_8}  + {1'b0, s1_9};
    assign s2_5 = {1'b0, s1_10} + {1'b0, s1_11};
    assign s2_6 = {1'b0, s1_12} + {1'b0, s1_13};
    assign s2_7 = {1'b0, s1_14} + {1'b0, s1_15};

    // Level 3: 8 x 18-bit -> 4 x 19-bit
    wire [18:0] s3_0, s3_1, s3_2, s3_3;
    assign s3_0 = {1'b0, s2_0} + {1'b0, s2_1};
    assign s3_1 = {1'b0, s2_2} + {1'b0, s2_3};
    assign s3_2 = {1'b0, s2_4} + {1'b0, s2_5};
    assign s3_3 = {1'b0, s2_6} + {1'b0, s2_7};

    // Level 4: 4 x 19-bit -> 2 x 20-bit
    wire [19:0] s4_0, s4_1;
    assign s4_0 = {1'b0, s3_0} + {1'b0, s3_1};
    assign s4_1 = {1'b0, s3_2} + {1'b0, s3_3};

    // Level 5: 2 x 20-bit -> 1 x 21-bit
    assign tree_out = {1'b0, s4_0} + {1'b0, s4_1};

endmodule