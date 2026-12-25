
`timescale 1ns/1ps

module tb_uart_tx;

    reg clk;
    reg rst;
    reg baud_tick;

    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    // DUT instantiation
    uart_tx dut (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // Generate 50 MHz clock
    always #10 clk = ~clk;

    // Main test sequence
    // Main test sequence
initial begin

    $dumpfile("simulation/waveforms/uart_tx.vcd");
    $dumpvars(0, tb_uart_tx);

    // Initialize signals
        clk = 0;
        rst = 1;
        baud_tick = 0;
        tx_start = 0;
        tx_data = 8'b00000000;

        // Release reset
        #40;
        rst = 0;

        // Provide data
        #20;
        tx_data = 8'b01010011;
        tx_start = 1;

        #20;
        tx_start = 0;

        // Wait for transmission completion
        wait(tx_done == 1);

        $display("Transmission completed at time=%0t", $time);
        $display("Final TX = %b", tx);

        #40;
        $finish;

    end

    // Generate baud tick
    integer baud_counter;

    initial begin

        baud_counter = 0;

        forever begin
            @(negedge clk);

            if (baud_counter == 5207) begin
                baud_tick = 1;
                baud_counter = 0;
            end
            else begin
                baud_tick = 0;
                baud_counter = baud_counter + 1;
            end
        end

    end

endmodule
