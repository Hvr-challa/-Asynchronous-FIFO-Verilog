`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 10:19:09 PM
// Design Name: 
// Module Name: reset_sync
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

//`timescale 1ns / 1ps

module reset_sync
(
    input clk,
    input arst,
    output srst
);

    reg [1:0] reset_ff;

    always @(posedge clk or posedge arst)
    begin
        if (arst)
            reset_ff <= 2'b11;

        else
            reset_ff <= {reset_ff[0], 1'b0};
    end

    assign srst = reset_ff[1];

endmodule
