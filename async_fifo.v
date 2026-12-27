`timescale 1ns / 1ps

module async_fifo
#(
    parameter data_width = 8,
    parameter addr_width = 3,
    parameter depth = 8,
    parameter ptr_width = addr_width + 1
)
(
    input wr_clk,
    input rd_clk,
    input rst,

    input wr_en,
    input rd_en,

    input [data_width-1:0] data_in,

    output [data_width-1:0] data_out,

    // STATUS FLAGS
    output full,
    output empty,
    output almost_full,
    output almost_empty,

    // BINARY POINTERS
    output [ptr_width-1:0] wr_bin,
    output [ptr_width-1:0] rd_bin,

    // GRAY POINTERS
    output [ptr_width-1:0] wr_gray,
    output [ptr_width-1:0] rd_gray,

    // RESET RECOVERY STATUS
    output wr_rst_busy,
    output rd_rst_busy
);


// ===================================
// INTERNAL WIRES
// ===================================

wire [addr_width-1:0] wr_addr;
wire [addr_width-1:0] rd_addr;

wire [ptr_width-1:0] wr_gray_sync;
wire [ptr_width-1:0] rd_gray_sync;

wire wr_rst;
wire rd_rst;

wire fifo_wr_en;
wire fifo_rd_en;

wire memory_wr_en;
wire memory_rd_en;


// ===================================
// RESET RECOVERY REGISTERS
// ===================================

reg [1:0] wr_recovery;
reg [1:0] rd_recovery;


// WRITE DOMAIN RECOVERY

always @(posedge wr_clk or posedge wr_rst)
begin
    if (wr_rst)
        wr_recovery <= 2'b11;

    else
        wr_recovery <= {wr_recovery[0], 1'b0};
end

assign wr_rst_busy = |wr_recovery;


// READ DOMAIN RECOVERY

always @(posedge rd_clk or posedge rd_rst)
begin
    if (rd_rst)
        rd_recovery <= 2'b11;

    else
        rd_recovery <= {rd_recovery[0], 1'b0};
end

assign rd_rst_busy = |rd_recovery;


// ===================================
// FIFO ENABLE SIGNALS
// ===================================

// Block operations during reset recovery

assign fifo_wr_en = wr_en && !wr_rst_busy;
assign fifo_rd_en = rd_en && !rd_rst_busy;


// Block memory operations when FIFO is full or empty

assign memory_wr_en = fifo_wr_en && !full;
assign memory_rd_en = fifo_rd_en && !empty;


// ===================================
// MODULE 1: FIFO WRITE AND READ LOGIC
// ===================================

fifo_write_read
#(
    .ADDR_WIDTH(addr_width),
    .PTR_WIDTH(ptr_width)
)
pointer_control
(
    .wr_clk(wr_clk),
    .rd_clk(rd_clk),

    .wr_rst(wr_rst),
    .rd_rst(rd_rst),

    .wr_en(fifo_wr_en),
    .rd_en(fifo_rd_en),

    .full(full),
    .empty(empty),

    .almost_full(almost_full),
    .almost_empty(almost_empty),

    .wr_addr(wr_addr),
    .rd_addr(rd_addr),

    .wr_bin(wr_bin),
    .rd_bin(rd_bin),

    .wr_gray(wr_gray),
    .rd_gray(rd_gray),

    .wr_gray_sync(wr_gray_sync),
    .rd_gray_sync(rd_gray_sync)
);


// ===================================
// MODULE 2: WRITE POINTER SYNCHRONIZER
// ===================================

// Write Gray pointer crosses into read clock domain

sync
#(
    .width(ptr_width)
)
write_sync
(
    .clk(rd_clk),
    .rst(rd_rst),

    .data_in(wr_gray),
    .data_out(wr_gray_sync)
);


// ===================================
// MODULE 3: READ POINTER SYNCHRONIZER
// ===================================

// Read Gray pointer crosses into write clock domain

sync
#(
    .width(ptr_width)
)
read_sync
(
    .clk(wr_clk),
    .rst(wr_rst),

    .data_in(rd_gray),
    .data_out(rd_gray_sync)
);


// ===================================
// MODULE 4: FIFO MEMORY
// ===================================

fifo_memory
#(
    .data_width(data_width),
    .addr_width(addr_width),
    .depth(depth)
)
memory
(
    .wr_clk(wr_clk),
    .rd_clk(rd_clk),

    .wr_enb(memory_wr_en),
    .rd_enb(memory_rd_en),

    .wr_addr(wr_addr),
    .rd_addr(rd_addr),

    .data_in(data_in),
    .data_out(data_out)
);


// ===================================
// MODULE 5: WRITE RESET SYNCHRONIZER
// ===================================

reset_sync write_reset
(
    .clk(wr_clk),
    .arst(rst),
    .srst(wr_rst)
);


// ===================================
// MODULE 6: READ RESET SYNCHRONIZER
// ===================================

reset_sync read_reset
(
    .clk(rd_clk),
    .arst(rst),
    .srst(rd_rst)
);


endmodule
