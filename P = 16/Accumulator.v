`timescale 1ns / 1ps
module accumulator(
    input clk,
    input rst,       
    input clear,           
    input enable,          
    input [19:0] tree_out, 
    output [25:0] result,  
    output done           
);
    reg [25:0] running_total;
    reg [5:0]  cycle_count;     // 64 rounds, needs 6 bits
    reg done_reg;
    always @ (posedge clk) begin
        if (!rst) begin
            // synchronous reset 
            running_total <= 26'd0;
            cycle_count   <= 6'd0;
            done_reg      <= 1'b0;
        end else if (clear) begin
          
            running_total <= 26'd0;
            cycle_count   <= 6'd0;
            done_reg      <= 1'b0;
        end else begin       
            if (enable) begin
                running_total <= running_total + {6'b0, tree_out};
                cycle_count   <= cycle_count + 1;
                if (cycle_count == 6'd63)
                    done_reg <= 1'b1;
            end
            if (!enable) begin
                done_reg      <= 1'b0;
                cycle_count   <= 6'd0;
            end
        end
    end
    assign result = running_total;
    assign done   = done_reg;
endmodule