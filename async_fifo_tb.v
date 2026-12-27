`timescale 1ns / 1ps

module async_fifo_tb;

// INPUTS
reg wr_clk;
reg rd_clk;
reg rst;
reg wr_en;
reg rd_en;
reg [7:0] data_in;

// OUTPUTS
wire [7:0] data_out;

wire full;
wire empty;
wire almost_full;
wire almost_empty;

wire wr_rst_busy;
wire rd_rst_busy;

// POINTERS
wire [3:0] wr_bin;
wire [3:0] rd_bin;

wire [3:0] wr_gray;
wire [3:0] rd_gray;


// FIFO INSTANTIATION
async_fifo uut
(
    .wr_clk(wr_clk),
    .rd_clk(rd_clk),
    .rst(rst),

    .wr_en(wr_en),
    .rd_en(rd_en),

    .data_in(data_in),
    .data_out(data_out),

    .full(full),
    .empty(empty),

    .almost_full(almost_full),
    .almost_empty(almost_empty),

    .wr_bin(wr_bin),
    .rd_bin(rd_bin),

    .wr_gray(wr_gray),
    .rd_gray(rd_gray),
    .wr_rst_busy(wr_rst_busy),
    .rd_rst_busy(rd_rst_busy)
);


// WRITE CLOCK: 10 ns period
initial begin
    wr_clk = 0;
    forever #5 wr_clk = ~wr_clk;
end


// READ CLOCK: 20 ns period
initial begin
    rd_clk = 0;
    forever #10 rd_clk = ~rd_clk;
end

// write task
task write_data(input [7:0] data);
begin
    @(negedge wr_clk);

    if (!full && !wr_rst_busy)
    begin
        wr_en = 1;
        data_in = data;

        @(posedge wr_clk);
        #1;

        $display(
            "TIME=%0t WRITE DATA=%h WR_BIN=%b WR_GRAY=%b FULL=%b EMPTY=%b AF=%b AE=%b",
            $time, data, wr_bin, wr_gray,
            full, empty, almost_full, almost_empty
        );

        @(negedge wr_clk);
        wr_en = 0;
    end
    else
    begin
        wr_en = 0;
        $display(
            "TIME=%0t WRITE REJECTED DATA=%h FULL=%b RESET_BUSY=%b",
            $time, data, full, wr_rst_busy
        );
    end
end
endtask

// READ TASK
task read_data;
begin
    @(negedge rd_clk);

    if (!empty && !rd_rst_busy)
    begin
        rd_en = 1;

        @(posedge rd_clk);
        #1;

        $display(
            "TIME=%0t READ DATA=%h RD_BIN=%b RD_GRAY=%b FULL=%b EMPTY=%b",
            $time, data_out, rd_bin, rd_gray, full, empty
        );

        @(negedge rd_clk);
        rd_en = 0;
    end
    else
    begin
        rd_en = 0;
        $display(
            "TIME=%0t READ REJECTED EMPTY=%b RESET_BUSY=%b",
            $time, empty, rd_rst_busy
        );
    end
end
endtask


// MAIN TEST
initial
begin

    $display("-------------------------------------------");
    $display("       ASYNCHRONOUS FIFO TEST STARTED      ");
    $display("-------------------------------------------");

    // INITIAL VALUES
    rst = 1;
    wr_en = 0;
    rd_en = 0;
    data_in = 0;

    #50;
    rst = 0;

    // WAIT FOR INITIAL RECOVERY
    wait(wr_rst_busy == 0 && rd_rst_busy == 0);

    $display("\nINITIAL RESET RECOVERY COMPLETED");

    $display("FULL=%b EMPTY=%b AF=%b AE=%b",
              full, empty, almost_full, almost_empty);


    // ===================================
    // TEST 1: WRITE FOUR VALUES
    // ===================================

    $display("\nTEST 1: WRITING FOUR VALUES");

    write_data(8'h10);
    write_data(8'h20);
    write_data(8'h30);
    write_data(8'h40);

    repeat(3) @(posedge rd_clk);


    // ===================================
    // TEST 2: READ FOUR VALUES
    // ===================================

    $display("\nTEST 2: READING FOUR VALUES");

    read_data();
    read_data();
    read_data();
    read_data();

    repeat(3) @(posedge rd_clk);

    $display("FIFO EMPTY STATUS = %b", empty);


    // ===================================
    // TEST 3: CHECK FIFO FULL
    // ===================================

    $display("\nTEST 3: CHECKING FIFO FULL");

    write_data(8'h01);
    write_data(8'h02);
    write_data(8'h03);
    write_data(8'h04);
    write_data(8'h05);
    write_data(8'h06);
    write_data(8'h07);
    write_data(8'h08);

    $display("FIFO FULL STATUS = %b", full);


    // ===================================
    // TEST 4: WRITE WHEN FULL
    // ===================================

    $display("\nTEST 4: WRITE WHEN FULL");

    write_data(8'hFF);


    // ===================================
    // TEST 5: READ ALL DATA
    // ===================================

    $display("\nTEST 5: READING ALL DATA");

    repeat(3) @(posedge rd_clk);

    read_data();
    read_data();
    read_data();
    read_data();
    read_data();
    read_data();
    read_data();
    read_data();

    repeat(3) @(posedge rd_clk);

    $display("FIFO EMPTY STATUS = %b", empty);


    // ===================================
    // TEST 6: READ WHEN EMPTY
    // ===================================

    $display("\nTEST 6: READ WHEN EMPTY");

    read_data();


    // ===================================
    // TEST 7: RESET RECOVERY
    // ===================================

    $display("\n-------------------------------------------");
    $display("       FIFO RESET RECOVERY TEST            ");
    $display("-------------------------------------------");

    // WRITE OLD DATA

    $display("\nWRITING OLD DATA BEFORE RESET");

    write_data(8'h10);
    write_data(8'h20);
    write_data(8'h30);
    write_data(8'h40);

    repeat(3) @(posedge rd_clk);

    $display("DATA STORED IN FIFO");

    // APPLY RESET

   // APPLY RESET
$display("\nRESET ASSERTED");

@(negedge wr_clk);
rst = 1;

#50;

$display("WR_BIN = %b", wr_bin);
$display("RD_BIN = %b", rd_bin);
$display("FULL = %b EMPTY = %b", full, empty);

$display("WR_RST_BUSY = %b RD_RST_BUSY = %b",
          wr_rst_busy, rd_rst_busy);

// RELEASE RESET
rst = 0;

$display("\nRESET RELEASED");

// WAIT FOR BOTH CLOCK DOMAINS TO RECOVER
$display("\nWAITING FOR FIFO RECOVERY");

wait(wr_rst_busy == 0 && rd_rst_busy == 0);

$display("\nWRITE RECOVERY COMPLETED");
$display("READ RECOVERY COMPLETED");

$display("WR_BIN = %b", wr_bin);
$display("RD_BIN = %b", rd_bin);
$display("FULL = %b EMPTY = %b", full, empty);

    // ===================================
    // TEST 8: WRITE NEW DATA
    // ===================================

    $display("\nTEST 8: WRITING NEW DATA");

    write_data(8'hAA);
    write_data(8'hBB);

    repeat(3) @(posedge rd_clk);


    // ===================================
    // TEST 9: READ NEW DATA
    // ===================================

    $display("\nTEST 9: READING NEW DATA");

    read_data();
    read_data();

    repeat(3) @(posedge rd_clk);

    $display("\nFIFO RESET RECOVERY TEST COMPLETED");


    // ===================================
    // FINAL
    // ===================================

    $display("\n-------------------------------------------");
    $display("       ALL FIFO TESTS COMPLETED            ");
    $display("-------------------------------------------");

    #50;
    $finish;

end
endmodule