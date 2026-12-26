`timescale 1ns/1ps

module tb_uart_fifo_controller;

    reg clk;
    reg rst;
    reg rx;

    wire tx;
    wire fifo_full;
    wire fifo_empty;

    reg [7:0] received;
    reg [7:0] received2;
    reg [7:0] received3;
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
    // Receive one UART byte from TX
task receive_byte;
    output [7:0] data;
    integer j;
    begin
        wait(tx == 0);

        // Wait for center of start bit
        #80;

        // Sample 8 data bits
        for (j = 0; j < 8; j = j + 1) begin
            #160;
            data[j] = tx;
        end

        // Wait for stop bit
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
    received2 = 0;
    received3 = 0;

    #40;
    rst = 0;

    $display("================================");
    $display("MULTIPLE BYTE UART FIFO TEST");
    $display("================================");

    // Send first byte
    send_byte(8'h53);

    // Receive first byte
    receive_byte(received);

    // Send second byte
    send_byte(8'hA5);

    // Receive second byte
    receive_byte(received2);

    // Send third byte
    send_byte(8'h3C);

    // Receive third byte
    receive_byte(received3);

    $display("Expected: 53 A5 3C");
    $display("Received: %h %h %h", received, received2, received3);

    if (received == 8'h53 &&
        received2 == 8'hA5 &&
        received3 == 8'h3C)
        $display("MULTIPLE BYTE TEST PASSED!");
    else
        $display("MULTIPLE BYTE TEST FAILED!");

    #100;
    $finish;

end

endmodule