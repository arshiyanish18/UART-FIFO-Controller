`timescale 1ns/1ps

module tb_uart_fifo_controller;

    reg clk;
    reg rst;
    reg rx;

    wire tx;
    wire fifo_full;
    wire fifo_empty;

    reg [7:0] received;
    integer i;

    // Complete UART FIFO Controller
    uart_fifo_controller #(
        .CLK_FREQ(1600),
        .BAUD_RATE(100),
        .DEPTH(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .tx(tx),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    // Send one UART byte (LSB first)
    task send_byte;
        input [7:0] data;
        begin
            rx = 0;
            #160;

            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #160;
            end

            rx = 1;
            #160;
        end
    endtask

    initial begin

        $dumpfile("simulation/tb_uart_fifo_controller.vcd");
        $dumpvars(0, tb_uart_fifo_controller);

        clk = 0;
        rst = 1;
        rx = 1;
        received = 0;

        #40;
        rst = 0;

        $display("================================");
        $display("UART FIFO CONTROLLER TEST");
        $display("================================");

        // Send byte to UART RX
        send_byte(8'h53);

        // Wait for UART TX start bit
        wait(tx == 0);

        // Sample start bit at its center
        #80;

        // Sample eight data bits
        for (i = 0; i < 8; i = i + 1) begin
            #160;
            received[i] = tx;
        end

        // Sample stop bit
        #160;

        $display("Expected data : 53");
        $display("Received data : %h", received);
        $display("Stop bit      : %b", tx);

        if (received == 8'h53 && tx == 1)
            $display("FINAL TEST PASSED!");
        else
            $display("FINAL TEST FAILED!");

        #100;
        $finish;

    end

endmodule