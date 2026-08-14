`timescale 1ns / 1ps
 
module parallel_vector_system_top(
    input clk,
    input rst,
    input start,
    input sw,
    output [15:0] led
);
 
    wire [25:0] result;  
    wire done;
 
    reg [7:0] vec_a [0:1023];
    reg [7:0] vec_b [0:1023];
    
    initial begin
        $readmemh("vec_a.mem", vec_a);
        $readmemh("vec_b.mem", vec_b);
    end
 
    // FSM state encoding
    localparam IDLE       = 3'b000;
    localparam LOAD       = 3'b001;
    localparam MULTIPLY   = 3'b010;
    localparam ACCUMULATE = 3'b011;
    localparam LATCH      = 3'b100;
 
    reg [2:0] state;
    reg [5:0] round;        // 6 bits to hold up to 64 (64 total rounds for P=16)
    reg [3:0] mult_cycle;   
    reg mult_start;   
    reg acc_enable;
    reg acc_clear;          
 
    // wires connecting multiplier outputs to adder tree inputs
    wire [15:0] product0,  product1,  product2,  product3;
    wire [15:0] product4,  product5,  product6,  product7;
    wire [15:0] product8,  product9,  product10, product11;
    wire [15:0] product12, product13, product14, product15;
 
    wire finish0,  finish1,  finish2,  finish3;
    wire finish4,  finish5,  finish6,  finish7;
    wire finish8,  finish9,  finish10, finish11;
    wire finish12, finish13, finish14, finish15;
 
    // wire from adder tree to accumulator (20 bits for P=16)
    wire [19:0] tree_out;
 
    reg [7:0] a_reg [0:15];
    reg [7:0] b_reg [0:15];
 
    multiplier_8x8 mult0  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[0]),  .b_in(b_reg[0]),
                           .out(product0),  .finish(finish0));
    multiplier_8x8 mult1  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[1]),  .b_in(b_reg[1]),
                           .out(product1),  .finish(finish1));
    multiplier_8x8 mult2  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[2]),  .b_in(b_reg[2]),
                           .out(product2),  .finish(finish2));
    multiplier_8x8 mult3  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[3]),  .b_in(b_reg[3]),
                           .out(product3),  .finish(finish3));
    multiplier_8x8 mult4  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[4]),  .b_in(b_reg[4]),
                           .out(product4),  .finish(finish4));
    multiplier_8x8 mult5  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[5]),  .b_in(b_reg[5]),
                           .out(product5),  .finish(finish5));
    multiplier_8x8 mult6  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[6]),  .b_in(b_reg[6]),
                           .out(product6),  .finish(finish6));
    multiplier_8x8 mult7  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[7]),  .b_in(b_reg[7]),
                           .out(product7),  .finish(finish7));
    multiplier_8x8 mult8  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[8]),  .b_in(b_reg[8]),
                           .out(product8),  .finish(finish8));
    multiplier_8x8 mult9  (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[9]),  .b_in(b_reg[9]),
                           .out(product9),  .finish(finish9));
    multiplier_8x8 mult10 (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[10]), .b_in(b_reg[10]),
                           .out(product10), .finish(finish10));
    multiplier_8x8 mult11 (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[11]), .b_in(b_reg[11]),
                           .out(product11), .finish(finish11));
    multiplier_8x8 mult12 (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[12]), .b_in(b_reg[12]),
                           .out(product12), .finish(finish12));
    multiplier_8x8 mult13 (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[13]), .b_in(b_reg[13]),
                           .out(product13), .finish(finish13));
    multiplier_8x8 mult14 (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[14]), .b_in(b_reg[14]),
                           .out(product14), .finish(finish14));
    multiplier_8x8 mult15 (.clk(clk), .rst(rst), .start(mult_start),
                           .a_in(a_reg[15]), .b_in(b_reg[15]),
                           .out(product15), .finish(finish15));
 
    adder_tree tree0 (
        .product0(product0),   .product1(product1),
        .product2(product2),   .product3(product3),
        .product4(product4),   .product5(product5),
        .product6(product6),   .product7(product7),
        .product8(product8),   .product9(product9),
        .product10(product10), .product11(product11),
        .product12(product12), .product13(product13),
        .product14(product14), .product15(product15),
        .tree_out(tree_out)
    );
 
    accumulator acc0 (
        .clk(clk), .rst(rst),
        .clear(acc_clear),
        .enable(acc_enable),
        .tree_out(tree_out),
        .result(result),
        .done(done)
    );
 
    always @ (posedge clk) begin
        if (!rst) begin
            state <= IDLE;
            round <= 6'd0;
            mult_cycle <= 4'd0;
            mult_start <= 1'b0;
            acc_enable <= 1'b0;
            acc_clear <= 1'b0;
        end else begin
            acc_clear <= 1'b0;
            case (state)
 
                IDLE: begin
                    mult_start <= 1'b0;
                    acc_enable <= 1'b0;
                    if (start) begin
                        round <= 6'd0;
                        acc_clear <= 1'b1;
                        state <= LOAD;
                    end
                end
 
                LOAD: begin
                    // load next 16 pairs from vectors
                    // round: which round out of 64 rounds (P=16, 1024/16 = 64)
                    // "round * 16 + x" = which element this round starts at + every consequent element
                    // so for example " 2 * 16 + x" = starting from element 32 then 33, 34, etc
                    a_reg[0]  <= vec_a[round * 16 + 0];
                    a_reg[1]  <= vec_a[round * 16 + 1];
                    a_reg[2]  <= vec_a[round * 16 + 2];
                    a_reg[3]  <= vec_a[round * 16 + 3];
                    a_reg[4]  <= vec_a[round * 16 + 4];
                    a_reg[5]  <= vec_a[round * 16 + 5];
                    a_reg[6]  <= vec_a[round * 16 + 6];
                    a_reg[7]  <= vec_a[round * 16 + 7];
                    a_reg[8]  <= vec_a[round * 16 + 8];
                    a_reg[9]  <= vec_a[round * 16 + 9];
                    a_reg[10] <= vec_a[round * 16 + 10];
                    a_reg[11] <= vec_a[round * 16 + 11];
                    a_reg[12] <= vec_a[round * 16 + 12];
                    a_reg[13] <= vec_a[round * 16 + 13];
                    a_reg[14] <= vec_a[round * 16 + 14];
                    a_reg[15] <= vec_a[round * 16 + 15];
                    b_reg[0]  <= vec_b[round * 16 + 0];
                    b_reg[1]  <= vec_b[round * 16 + 1];
                    b_reg[2]  <= vec_b[round * 16 + 2];
                    b_reg[3]  <= vec_b[round * 16 + 3];
                    b_reg[4]  <= vec_b[round * 16 + 4];
                    b_reg[5]  <= vec_b[round * 16 + 5];
                    b_reg[6]  <= vec_b[round * 16 + 6];
                    b_reg[7]  <= vec_b[round * 16 + 7];
                    b_reg[8]  <= vec_b[round * 16 + 8];
                    b_reg[9]  <= vec_b[round * 16 + 9];
                    b_reg[10] <= vec_b[round * 16 + 10];
                    b_reg[11] <= vec_b[round * 16 + 11];
                    b_reg[12] <= vec_b[round * 16 + 12];
                    b_reg[13] <= vec_b[round * 16 + 13];
                    b_reg[14] <= vec_b[round * 16 + 14];
                    b_reg[15] <= vec_b[round * 16 + 15];
                    mult_start <= 1'b0; 
                    acc_enable <= 1'b0;
                    mult_cycle <= 4'd0;
                    state <= MULTIPLY;
                end
 
                MULTIPLY: begin
                    mult_start <= 1'b1;
                    acc_enable <= 1'b0;
                    mult_cycle <= mult_cycle + 1;
                    if (mult_cycle == 4'd7)
                        state <= ACCUMULATE;
                end
 
                ACCUMULATE: begin
                    mult_start <= 1'b0;
                    acc_enable <= 1'b1;
                    state      <= LATCH;
                end
                
                LATCH: begin
                    acc_enable <= 1'b0;
                    round  <= round + 1;
                    if (round == 6'd63)
                        state <= IDLE;
                    else
                        state <= LOAD;
                end 
 
            endcase
        end
    end
    
    assign led = sw ? {6'b000000, result[25:16]} : result[15:0];
 
endmodule