module uart_rx_fifo #(
    parameter CLKS_PER_BIT = 5208,
    parameter DEPTH = 16
) (
    input wire clk,
    input wire rst,
    input wire rx,
    input wire rd_en,

    output wire [7:0] dout,
    output wire full,
    output wire empty,
    output wire rx_busy
);

    wire [7:0] rx_data;
    wire rx_done;
    wire wr_en;

    // Write only when a byte is received and FIFO is not full
    assign wr_en = rx_done && !full;

    // UART Receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy)
    );

    // FIFO
    fifo #(
        .DATA_WIDTH(8),
        .DEPTH(DEPTH)
    ) fifo_inst (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(rx_data),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

endmodule