
`timescale 1ns / 1ps

module fifo_write_read
#(
    parameter ADDR_WIDTH = 3,
    parameter PTR_WIDTH = 4
)
(
    input wr_clk,
    input rd_clk,
   // input rst,
   
   input wr_rst,
   input rd_rst,

    input wr_en,
    input rd_en,

    output reg full,
    output reg empty,
    output reg almost_full,
    output reg almost_empty,

    output [ADDR_WIDTH-1:0] wr_addr,
    output [ADDR_WIDTH-1:0] rd_addr,

    output [PTR_WIDTH-1:0] wr_gray,
    output [PTR_WIDTH-1:0] rd_gray,

    output reg [PTR_WIDTH-1:0] wr_bin,
    output reg [PTR_WIDTH-1:0] rd_bin,

    input [PTR_WIDTH-1:0] wr_gray_sync,
    input [PTR_WIDTH-1:0] rd_gray_sync
);

// ------------------------------------------------
// INTERNAL SIGNALS
// ------------------------------------------------

wire [PTR_WIDTH-1:0] wr_bin_next;
wire [PTR_WIDTH-1:0] rd_bin_next;

wire [PTR_WIDTH-1:0] wr_gray_next;
wire [PTR_WIDTH-1:0] rd_gray_next;

wire [PTR_WIDTH-1:0] rd_bin_sync;
wire [PTR_WIDTH-1:0] wr_bin_sync;

wire [PTR_WIDTH-1:0] wr_count_next;
wire [PTR_WIDTH-1:0] rd_count_next;

wire full_next;
wire empty_next;

// FIFO depth and thresholds

localparam DEPTH = (1 << ADDR_WIDTH);

localparam [PTR_WIDTH-1:0] ALMOST_FULL_LEVEL = DEPTH - 1;
localparam [PTR_WIDTH-1:0] ALMOST_EMPTY_LEVEL = 1;


// ------------------------------------------------
// NEXT BINARY POINTERS
// ------------------------------------------------

assign wr_bin_next = wr_bin + (wr_en && !full);

assign rd_bin_next = rd_bin + (rd_en && !empty);


// ------------------------------------------------
// BINARY TO GRAY CONVERSION
// ------------------------------------------------

assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;

assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;


// Current Gray pointers

assign wr_gray = (wr_bin >> 1) ^ wr_bin;

assign rd_gray = (rd_bin >> 1) ^ rd_bin;


// ------------------------------------------------
// MEMORY ADDRESSES
// ------------------------------------------------

assign wr_addr = wr_bin[ADDR_WIDTH-1:0];

assign rd_addr = rd_bin[ADDR_WIDTH-1:0];


// ------------------------------------------------
// GRAY TO BINARY CONVERSION
// ------------------------------------------------

function [PTR_WIDTH-1:0] gray_to_bin;

    input [PTR_WIDTH-1:0] gray;
    integer i;

    begin

        gray_to_bin[PTR_WIDTH-1] = gray[PTR_WIDTH-1];

        for (i = PTR_WIDTH-2; i >= 0; i = i-1)
        begin
            gray_to_bin[i] = gray_to_bin[i+1] ^ gray[i];
        end

    end

endfunction


assign rd_bin_sync = gray_to_bin(rd_gray_sync);

assign wr_bin_sync = gray_to_bin(wr_gray_sync);


// ------------------------------------------------
// ALMOST FULL AND ALMOST EMPTY CALCULATIONS
// ------------------------------------------------

// Estimated FIFO occupancy

assign wr_count_next = wr_bin_next - rd_bin_sync;

assign rd_count_next = wr_bin_sync - rd_bin_next;


// ------------------------------------------------
// FULL DETECTION
// ------------------------------------------------

assign full_next =
    (wr_gray_next ==
    {
        ~rd_gray_sync[PTR_WIDTH-1:PTR_WIDTH-2],
         rd_gray_sync[PTR_WIDTH-3:0]
    });


// ------------------------------------------------
// EMPTY DETECTION
// ------------------------------------------------

assign empty_next = (rd_gray_next == wr_gray_sync);


// ------------------------------------------------
// WRITE POINTER AND STATUS UPDATE
// ------------------------------------------------

always @(posedge wr_clk or posedge wr_rst)
begin

    if (wr_rst)
    begin

        wr_bin <= 0;
        full <= 0;
        almost_full <= 0;

    end

    else
    begin

        wr_bin <= wr_bin_next;

        full <= full_next;

        if (wr_count_next >= ALMOST_FULL_LEVEL)
            almost_full <= 1;
        else
            almost_full <= 0;

    end

end


// ------------------------------------------------
// READ POINTER AND STATUS UPDATE
// ------------------------------------------------

always @(posedge rd_clk or posedge rd_rst)
begin

    if (rd_rst)
    begin

        rd_bin <= 0;
        empty <= 1;
        almost_empty <= 1;

    end

    else
    begin

        rd_bin <= rd_bin_next;

        empty <= empty_next;

        if (rd_count_next <= ALMOST_EMPTY_LEVEL)
            almost_empty <= 1;
        else
            almost_empty <= 0;

    end

end

endmodule
