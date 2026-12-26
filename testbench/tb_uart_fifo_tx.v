`timescale 1ns/1ps

module tb_uart_fifo_tx;

    reg clk;
    reg rst;
    reg baud_tick;

    reg wr_en;
    reg rd_en;

    reg [7:0] din;

    wire [7:0] fifo_dout;
    wire full;
    wire empty;

    wire fifo_rd_en;
    wire tx;
    wire tx_busy;
    wire tx_done;

    reg [7:0] received;
    integer i;

    // FIFO
    fifo #(
        .DATA_WIDTH(8),
        .DEPTH(4)
    ) fifo_inst (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(fifo_rd_en),
        .din(din),
        .dout(fifo_dout),
        .full(full),
        .empty(empty)
    );

    // FIFO to UART TX controller
    uart_fifo_tx controller (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .fifo_dout(fifo_dout),
        .fifo_empty(empty),
        .fifo_rd_en(fifo_rd_en),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // Clock
    always #5 clk = ~clk;

    // Generate baud tick every 16 clock cycles
    reg [3:0] baud_count;

    always @(posedge clk) begin
        if (rst) begin
            baud_count <= 0;
            baud_tick <= 0;
        end
        else if (baud_count == 15) begin
            baud_count <= 0;
            baud_tick <= 1;
        end
        else begin
            baud_count <= baud_count + 1;
            baud_tick <= 0;
        end
    end

    initial begin

        $dumpfile("simulation/tb_uart_fifo_tx.vcd");
        $dumpvars(0, tb_uart_fifo_tx);

        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        din = 0;
        baud_tick = 0;
        received = 0;

        #40;
        rst = 0;

        // Write byte into FIFO
        @(negedge clk);
        din = 8'h53;
        wr_en = 1;

        @(negedge clk);
        wr_en = 0;

        $display("Byte written into FIFO: 53");

        // Wait for UART transmission to begin
        wait(tx_busy == 1);

        // Wait for start bit
        wait(tx == 0);
        #80;

        if (tx != 0)
            $display("ERROR: Invalid start bit");

        // Sample 8 data bits
        for (i = 0; i < 8; i = i + 1) begin
            #160;
            received[i] = tx;
        end

        // Sample stop bit
        #160;

        $display("Expected data: 53");
        $display("Received data: %h", received);
        $display("Stop bit: %b", tx);

        if (received == 8'h53 && tx == 1)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        wait(tx_done == 1);

        #50;
        $finish;

    end

endmodule