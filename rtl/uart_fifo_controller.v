module uart_fifo_controller #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 9600,
    parameter DEPTH = 16
) (
    input wire clk,
    input wire rst,

    input wire rx,

    output wire tx,

    output wire fifo_full,
    output wire fifo_empty
);
    // Baud generator signal
    wire baud_tick;

    // FIFO signals
    wire [7:0] fifo_dout;
    wire fifo_rd_en;

    // UART status signals
    wire rx_busy;
    wire tx_busy;
    wire tx_done;
        // UART RX signals
    wire [7:0] rx_data;
    wire rx_done;

    // FIFO write control
    wire fifo_wr_en;

    assign fifo_wr_en = rx_done && !fifo_full;
        // UART Receiver
    uart_rx #(
        .CLKS_PER_BIT(CLK_FREQ / BAUD_RATE)
    ) rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy)
    );
        // Baud Generator
    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_inst (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );
        // FIFO Buffer
    fifo #(
        .DATA_WIDTH(8),
        .DEPTH(DEPTH)
    ) fifo_inst (
        .clk(clk),
        .rst(rst),
        .wr_en(fifo_wr_en),
        .rd_en(fifo_rd_en),
        .din(rx_data),
        .dout(fifo_dout),
        .full(fifo_full),
        .empty(fifo_empty)
    );
        // FIFO to UART TX Controller
    uart_fifo_tx tx_controller (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),

        .fifo_dout(fifo_dout),
        .fifo_empty(fifo_empty),
        .fifo_rd_en(fifo_rd_en),

        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );
endmodule