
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

    #1;
    $display("Before underflow attempt: EMPTY=%b", empty);

    // Attempt to read from empty FIFO
    @(negedge clk);
    rd_en = 1;

    @(posedge clk);
    #1;

    $display("After underflow attempt: EMPTY=%b", empty);

    @(negedge clk);
    rd_en = 0;

    #10;
    $finish;

end

endmodule