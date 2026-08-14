`timescale 1ns / 1ps
module accumulator(
    input clk,
    input rst,       
    input clear,           
    input enable,          
    input [17:0] tree_out, // 18-bit sum from adder tree (P=4)
    output [25:0] result,  // 26-bit final dot product result
    output done            // pulses high when all 256 rounds are done
);
    reg [25:0] running_total;
    reg [7:0]  cycle_count;     // 256 rounds, needs 8 bits
    reg done_reg;
    always @ (posedge clk) begin
        if (!rst) begin
            // synchronous reset 
            running_total <= 26'd0;
            cycle_count   <= 8'd0;
            done_reg      <= 1'b0;
        end else if (clear) begin
   
            running_total <= 26'd0;
            cycle_count   <= 8'd0;
            done_reg      <= 1'b0;
        end else begin       
            if (enable) begin
                running_total <= running_total + {8'b0, tree_out};
                cycle_count   <= cycle_count + 1;
                if (cycle_count == 8'd255)
                    done_reg <= 1'b1;
            end
            if (!enable) begin
                done_reg      <= 1'b0;
                cycle_count   <= 8'd0;
            end
        end
    end
    assign result = running_total;
    assign done   = done_reg;
endmodule