`timescale 1ns/1ps

module tb_uart_rx_fifo;

    reg clk;
    reg rst;
    reg rx;
    reg rd_en;

    wire [7:0] dout;
    wire full;
    wire empty;
    wire rx_busy;

    // DUT
    uart_rx_fifo #(
        .CLKS_PER_BIT(16),
        .DEPTH(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rd_en(rd_en),
        .dout(dout),
        .full(full),
        .empty(empty),
        .rx_busy(rx_busy)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Send one UART byte (LSB first)
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            rx = 0;       // Start bit
            #160;

            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #160;
            end

            rx = 1;       // Stop bit
            #160;
        end
    endtask

    initial begin
        $dumpfile("simulation/tb_uart_rx_fifo.vcd");
        $dumpvars(0, tb_uart_rx_fifo);

        clk = 0;
        rst = 1;
        rx = 1;
        rd_en = 0;

        #40;
        rst = 0;

        $display("TEST: UART RX to FIFO");

        send_byte(8'h53);

        #100;

        $display("FIFO empty = %b", empty);

        // Read received byte
        rd_en = 1;
        #10;
        rd_en = 0;

        #20;

        $display("FIFO DATA = %h", dout);

        if (dout == 8'h53)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        #50;
        $finish;
    end

endmodule