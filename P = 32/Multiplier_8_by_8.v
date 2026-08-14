`timescale 1ns / 1ps

module multiplier_8x8(
    input [7:0] a_in, //changed to 8 bits because we're dealing with INT8 values
    input [7:0] b_in,
    input clk,
    input rst,      
    input start,    
    output [15:0] out, // worst case scenario for INT8 is 255 x 255, needs 16 bits
    output finish
);

    reg [15:0] out_reg; // accumulates the running total during the shift-and-add algorithm
    reg [15:0] a_in_reg; // wide enough to shift left 8 times
    reg [7:0] b_in_reg;
    reg [3:0] bits;       
    reg finish_reg;

    always @ (posedge clk) begin
        if (!rst) begin
            // synchronous reset - changed the old negedge rst which only triggers on the falling edge of reset
            out_reg    <= 16'd0;
            a_in_reg   <= 16'd0;
            b_in_reg   <= 8'd0;
            bits       <= 4'd0;
            finish_reg <= 1'b0;
        end else begin
            case (start)
                1'b0: begin
                    // loads inputs for multiplication
                    a_in_reg   <= {8'b0, a_in};  
                    b_in_reg   <= b_in;
                    out_reg    <= 16'd0;
                    bits       <= 4'd8;           
                    finish_reg <= 1'b0;
                end
                1'b1: begin
                    if (finish_reg == 1'b0) begin
                        // shift and add algorithm
                        if (b_in_reg[0] == 1'b1)
                            out_reg <= out_reg + a_in_reg; // if the lowest bit of B is 1, add shifted A to accumulator
                        a_in_reg <= a_in_reg << 1;   // shift A left
                        b_in_reg <= b_in_reg >> 1;   // shift B right to bring lowest bit to index[0]
                        bits     <= bits - 1;
                        if (bits == 4'd1)           
                            finish_reg <= 1'b1;
                    end
                end
            endcase
        end
    end

    assign out = out_reg;
    assign finish = finish_reg;

endmodule
