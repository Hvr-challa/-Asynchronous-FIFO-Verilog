`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 09:32:40 PM
// Design Name: 
// Module Name: sync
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


module sync#(parameter width=4)
(
input clk,
input rst,
input [width-1:0] data_in,
output reg[width-1:0]data_out

    );
    
    reg[width-1:0]sync1;
    
    always @(posedge clk or posedge rst) 
    begin 
    if (rst)
    begin
    sync1 <=0;
    data_out <=0;
    
    end
    else
     begin
    sync1 <= data_in;
    data_out <=sync1;
    end
end    
    
endmodule
