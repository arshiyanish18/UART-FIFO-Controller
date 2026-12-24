
`timescale 1ns/1ps

module tb_fifo;

    // Testbench signals
    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [7:0] din;

    wire [7:0] dout;
    wire full;
    wire empty;

    // Instantiate FIFO
    fifo #(
        .DATA_WIDTH(8),
        .DEPTH(16)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    
initial begin

    clk   = 0;
    rst   = 1;
    wr_en = 0;
    rd_en = 0;
    din   = 0;

    // Reset FIFO
    #10;
    rst = 0;

    // Check initial status
    #1;
    $display("After reset: FULL=%b EMPTY=%b", full, empty);

    // Write 16 bytes into FIFO
    @(negedge clk);
    wr_en = 1;

    for (integer i = 0; i < 16; i = i + 1) begin
        din = i;
        @(negedge clk);
    end

    wr_en = 0;

    // Check FULL status
    #1;
    $display("After 16 writes: FULL=%b EMPTY=%b", full, empty);

    // Read all 16 bytes
    rd_en = 1;

    repeat (16) begin
        @(posedge clk);
        #1;
    end

    rd_en = 0;

    // Check EMPTY status
    #1;
    $display("After 16 reads: FULL=%b EMPTY=%b", full, empty);

    #10;
    $finish;

end
endmodule