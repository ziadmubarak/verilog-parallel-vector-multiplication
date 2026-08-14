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
    reg [7:0] round;        // 8 bits to hold up to 256 (256 total rounds for P=4)
    reg [3:0] mult_cycle;   // 8 cycles per multiplication
    reg mult_start;   
    reg acc_enable;
    reg acc_clear;          // pulse high to clear running total at start of run

    // wires connecting multiplier outputs to adder tree inputs
    wire [15:0] product0, product1, product2, product3;


    wire finish0, finish1, finish2, finish3;

    // wire from adder tree to accumulator (18 bits for P=4)
    wire [17:0] tree_out;


    reg [7:0] a_reg [0:3];
    reg [7:0] b_reg [0:3];

    // all the multipliers share the same clk, rst, and mult_start signals
    multiplier_8x8 mult0 (.clk(clk), .rst(rst), .start(mult_start),
                          .a_in(a_reg[0]), .b_in(b_reg[0]),
                          .out(product0), .finish(finish0));
    multiplier_8x8 mult1 (.clk(clk), .rst(rst), .start(mult_start),
                          .a_in(a_reg[1]), .b_in(b_reg[1]),
                          .out(product1), .finish(finish1));
    multiplier_8x8 mult2 (.clk(clk), .rst(rst), .start(mult_start),
                          .a_in(a_reg[2]), .b_in(b_reg[2]),
                          .out(product2), .finish(finish2));
    multiplier_8x8 mult3 (.clk(clk), .rst(rst), .start(mult_start),
                          .a_in(a_reg[3]), .b_in(b_reg[3]),
                          .out(product3), .finish(finish3));

    adder_tree tree0 (
        .product0(product0), .product1(product1),
        .product2(product2), .product3(product3),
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
            round <= 8'd0;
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
                        round <= 8'd0;
                        acc_clear <= 1'b1;
                        state <= LOAD;
                    end
                end

                LOAD: begin
                    // load next 4 pairs from vectors
                    // round: which round out of 256 rounds (P=4, 1024/4 = 256)
                    // "round * 4 + x" = which element this round starts at + every consequent element
                    // e.g " 2 * 4 + x" = starting from element 8 then 9, 10, 11
                    a_reg[0] <= vec_a[round * 4 + 0];
                    a_reg[1] <= vec_a[round * 4 + 1];
                    a_reg[2] <= vec_a[round * 4 + 2];
                    a_reg[3] <= vec_a[round * 4 + 3];
                    b_reg[0] <= vec_b[round * 4 + 0];
                    b_reg[1] <= vec_b[round * 4 + 1];
                    b_reg[2] <= vec_b[round * 4 + 2];
                    b_reg[3] <= vec_b[round * 4 + 3];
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
    
                    acc_enable <= 1'b0;
                    round  <= round + 1;
                    if (round == 8'd255)
                        state <= IDLE;
                    else
                        state <= LOAD;
                end 

            endcase
        end
    end
    
    assign led = sw ? {6'b000000, result[25:16]} : result[15:0];

endmodule