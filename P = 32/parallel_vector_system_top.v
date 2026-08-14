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
    reg [4:0] round;        // 5 bits to hold up to 32 (32 total rounds for P=32)
    reg [3:0] mult_cycle;   // 8 cycles per multiplication
    reg mult_start;   
    reg acc_enable;
    reg acc_clear;          // pulse high to clear running total at start of run

    // wires connecting multiplier outputs to adder tree inputs
    wire [15:0] product0,  product1,  product2,  product3;
    wire [15:0] product4,  product5,  product6,  product7;
    wire [15:0] product8,  product9,  product10, product11;
    wire [15:0] product12, product13, product14, product15;
    wire [15:0] product16, product17, product18, product19;
    wire [15:0] product20, product21, product22, product23;
    wire [15:0] product24, product25, product26, product27;
    wire [15:0] product28, product29, product30, product31;

    // wires for signals indiciating multipliers are finished
    wire finish0,  finish1,  finish2,  finish3;
    wire finish4,  finish5,  finish6,  finish7;
    wire finish8,  finish9,  finish10, finish11;
    wire finish12, finish13, finish14, finish15;
    wire finish16, finish17, finish18, finish19;
    wire finish20, finish21, finish22, finish23;
    wire finish24, finish25, finish26, finish27;
    wire finish28, finish29, finish30, finish31;

    // wire from adder tree to accumulator (21 bits for P=32)
    wire [20:0] tree_out;

    // registers holding current 32 pairs being multiplied
    reg [7:0] a_reg [0:31];
    reg [7:0] b_reg [0:31];

    // all the multipliers share the same clk, rst, and mult_start signals
    multiplier_8x8 mult0  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[0]),  .b_in(b_reg[0]),  .out(product0),  .finish(finish0));
    multiplier_8x8 mult1  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[1]),  .b_in(b_reg[1]),  .out(product1),  .finish(finish1));
    multiplier_8x8 mult2  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[2]),  .b_in(b_reg[2]),  .out(product2),  .finish(finish2));
    multiplier_8x8 mult3  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[3]),  .b_in(b_reg[3]),  .out(product3),  .finish(finish3));
    multiplier_8x8 mult4  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[4]),  .b_in(b_reg[4]),  .out(product4),  .finish(finish4));
    multiplier_8x8 mult5  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[5]),  .b_in(b_reg[5]),  .out(product5),  .finish(finish5));
    multiplier_8x8 mult6  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[6]),  .b_in(b_reg[6]),  .out(product6),  .finish(finish6));
    multiplier_8x8 mult7  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[7]),  .b_in(b_reg[7]),  .out(product7),  .finish(finish7));
    multiplier_8x8 mult8  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[8]),  .b_in(b_reg[8]),  .out(product8),  .finish(finish8));
    multiplier_8x8 mult9  (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[9]),  .b_in(b_reg[9]),  .out(product9),  .finish(finish9));
    multiplier_8x8 mult10 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[10]), .b_in(b_reg[10]), .out(product10), .finish(finish10));
    multiplier_8x8 mult11 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[11]), .b_in(b_reg[11]), .out(product11), .finish(finish11));
    multiplier_8x8 mult12 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[12]), .b_in(b_reg[12]), .out(product12), .finish(finish12));
    multiplier_8x8 mult13 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[13]), .b_in(b_reg[13]), .out(product13), .finish(finish13));
    multiplier_8x8 mult14 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[14]), .b_in(b_reg[14]), .out(product14), .finish(finish14));
    multiplier_8x8 mult15 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[15]), .b_in(b_reg[15]), .out(product15), .finish(finish15));
    multiplier_8x8 mult16 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[16]), .b_in(b_reg[16]), .out(product16), .finish(finish16));
    multiplier_8x8 mult17 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[17]), .b_in(b_reg[17]), .out(product17), .finish(finish17));
    multiplier_8x8 mult18 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[18]), .b_in(b_reg[18]), .out(product18), .finish(finish18));
    multiplier_8x8 mult19 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[19]), .b_in(b_reg[19]), .out(product19), .finish(finish19));
    multiplier_8x8 mult20 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[20]), .b_in(b_reg[20]), .out(product20), .finish(finish20));
    multiplier_8x8 mult21 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[21]), .b_in(b_reg[21]), .out(product21), .finish(finish21));
    multiplier_8x8 mult22 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[22]), .b_in(b_reg[22]), .out(product22), .finish(finish22));
    multiplier_8x8 mult23 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[23]), .b_in(b_reg[23]), .out(product23), .finish(finish23));
    multiplier_8x8 mult24 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[24]), .b_in(b_reg[24]), .out(product24), .finish(finish24));
    multiplier_8x8 mult25 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[25]), .b_in(b_reg[25]), .out(product25), .finish(finish25));
    multiplier_8x8 mult26 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[26]), .b_in(b_reg[26]), .out(product26), .finish(finish26));
    multiplier_8x8 mult27 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[27]), .b_in(b_reg[27]), .out(product27), .finish(finish27));
    multiplier_8x8 mult28 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[28]), .b_in(b_reg[28]), .out(product28), .finish(finish28));
    multiplier_8x8 mult29 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[29]), .b_in(b_reg[29]), .out(product29), .finish(finish29));
    multiplier_8x8 mult30 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[30]), .b_in(b_reg[30]), .out(product30), .finish(finish30));
    multiplier_8x8 mult31 (.clk(clk), .rst(rst), .start(mult_start), .a_in(a_reg[31]), .b_in(b_reg[31]), .out(product31), .finish(finish31));

    adder_tree tree0 (
        .product0(product0),   .product1(product1),
        .product2(product2),   .product3(product3),
        .product4(product4),   .product5(product5),
        .product6(product6),   .product7(product7),
        .product8(product8),   .product9(product9),
        .product10(product10), .product11(product11),
        .product12(product12), .product13(product13),
        .product14(product14), .product15(product15),
        .product16(product16), .product17(product17),
        .product18(product18), .product19(product19),
        .product20(product20), .product21(product21),
        .product22(product22), .product23(product23),
        .product24(product24), .product25(product25),
        .product26(product26), .product27(product27),
        .product28(product28), .product29(product29),
        .product30(product30), .product31(product31),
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
            round <= 5'd0;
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
                        round <= 5'd0;
                        acc_clear <= 1'b1;
                        state <= LOAD;
                    end
                end

                LOAD: begin
                    // load next 32 pairs from vectors
                    // round: which round out of 32 rounds (P=32, 1024/32 = 32)
                    // "round * 32 + x" = which element this round starts at + every consequent element
                    // e.g " 2 * 32 + x" = starting from element 64 then 65, 66, ... 95
                    a_reg[0]  <= vec_a[round * 32 + 0];
                    a_reg[1]  <= vec_a[round * 32 + 1];
                    a_reg[2]  <= vec_a[round * 32 + 2];
                    a_reg[3]  <= vec_a[round * 32 + 3];
                    a_reg[4]  <= vec_a[round * 32 + 4];
                    a_reg[5]  <= vec_a[round * 32 + 5];
                    a_reg[6]  <= vec_a[round * 32 + 6];
                    a_reg[7]  <= vec_a[round * 32 + 7];
                    a_reg[8]  <= vec_a[round * 32 + 8];
                    a_reg[9]  <= vec_a[round * 32 + 9];
                    a_reg[10] <= vec_a[round * 32 + 10];
                    a_reg[11] <= vec_a[round * 32 + 11];
                    a_reg[12] <= vec_a[round * 32 + 12];
                    a_reg[13] <= vec_a[round * 32 + 13];
                    a_reg[14] <= vec_a[round * 32 + 14];
                    a_reg[15] <= vec_a[round * 32 + 15];
                    a_reg[16] <= vec_a[round * 32 + 16];
                    a_reg[17] <= vec_a[round * 32 + 17];
                    a_reg[18] <= vec_a[round * 32 + 18];
                    a_reg[19] <= vec_a[round * 32 + 19];
                    a_reg[20] <= vec_a[round * 32 + 20];
                    a_reg[21] <= vec_a[round * 32 + 21];
                    a_reg[22] <= vec_a[round * 32 + 22];
                    a_reg[23] <= vec_a[round * 32 + 23];
                    a_reg[24] <= vec_a[round * 32 + 24];
                    a_reg[25] <= vec_a[round * 32 + 25];
                    a_reg[26] <= vec_a[round * 32 + 26];
                    a_reg[27] <= vec_a[round * 32 + 27];
                    a_reg[28] <= vec_a[round * 32 + 28];
                    a_reg[29] <= vec_a[round * 32 + 29];
                    a_reg[30] <= vec_a[round * 32 + 30];
                    a_reg[31] <= vec_a[round * 32 + 31];
                    b_reg[0]  <= vec_b[round * 32 + 0];
                    b_reg[1]  <= vec_b[round * 32 + 1];
                    b_reg[2]  <= vec_b[round * 32 + 2];
                    b_reg[3]  <= vec_b[round * 32 + 3];
                    b_reg[4]  <= vec_b[round * 32 + 4];
                    b_reg[5]  <= vec_b[round * 32 + 5];
                    b_reg[6]  <= vec_b[round * 32 + 6];
                    b_reg[7]  <= vec_b[round * 32 + 7];
                    b_reg[8]  <= vec_b[round * 32 + 8];
                    b_reg[9]  <= vec_b[round * 32 + 9];
                    b_reg[10] <= vec_b[round * 32 + 10];
                    b_reg[11] <= vec_b[round * 32 + 11];
                    b_reg[12] <= vec_b[round * 32 + 12];
                    b_reg[13] <= vec_b[round * 32 + 13];
                    b_reg[14] <= vec_b[round * 32 + 14];
                    b_reg[15] <= vec_b[round * 32 + 15];
                    b_reg[16] <= vec_b[round * 32 + 16];
                    b_reg[17] <= vec_b[round * 32 + 17];
                    b_reg[18] <= vec_b[round * 32 + 18];
                    b_reg[19] <= vec_b[round * 32 + 19];
                    b_reg[20] <= vec_b[round * 32 + 20];
                    b_reg[21] <= vec_b[round * 32 + 21];
                    b_reg[22] <= vec_b[round * 32 + 22];
                    b_reg[23] <= vec_b[round * 32 + 23];
                    b_reg[24] <= vec_b[round * 32 + 24];
                    b_reg[25] <= vec_b[round * 32 + 25];
                    b_reg[26] <= vec_b[round * 32 + 26];
                    b_reg[27] <= vec_b[round * 32 + 27];
                    b_reg[28] <= vec_b[round * 32 + 28];
                    b_reg[29] <= vec_b[round * 32 + 29];
                    b_reg[30] <= vec_b[round * 32 + 30];
                    b_reg[31] <= vec_b[round * 32 + 31];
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
                    // assert enable for one cycle so accumulator sees it
                    mult_start <= 1'b0;
                    acc_enable <= 1'b1;
                    state      <= LATCH;
                end
                
                LATCH: begin
                    // accumulator has now latched tree_out
                    // drop enable and move to next round
                    acc_enable <= 1'b0;
                    round  <= round + 1;
                    if (round == 5'd31)
                        state <= IDLE;
                    else
                        state <= LOAD;
                end 

            endcase
        end
    end
    
    assign led = sw ? {6'b000000, result[25:16]} : result[15:0];

endmodule