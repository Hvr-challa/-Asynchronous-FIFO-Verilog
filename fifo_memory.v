`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 09:41:33 PM
// Design Name: 
// Module Name: fifo_memory
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module fifo_memory
#(
parameter data_width=8,
parameter addr_width=3,
parameter depth=8
)

(
input wr_clk,
input rd_clk,
input wr_enb,
input rd_enb,
input[addr_width-1:0] wr_addr,
input [addr_width-1:0] rd_addr,
input [data_width-1:0] data_in,
output reg [data_width-1:0] data_out
    );
    reg [data_width-1:0]mem[0:depth-1];
    
    always @(posedge wr_clk )
    begin
    if (wr_enb)
    mem[wr_addr] <= data_in;
    end
    
    always @(posedge rd_clk)
    begin
    if (rd_enb)
    data_out <= mem[rd_addr];
    end
    
    
endmodule
