

module tb_uart_rx;

    reg clk;
    reg rst;
    reg rx;

    wire [7:0] rx_data;
    wire rx_done;
    wire rx_busy;

    localparam CLKS_PER_BIT = 16;

    // DUT
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Send valid UART byte
    task send_byte;
        input [7:0] data;
        integer i;

        begin
            // Start bit
            rx = 0;
            #(CLKS_PER_BIT * 10);

            // Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #(CLKS_PER_BIT * 10);
            end

            // Valid stop bit
            rx = 1;
            #(CLKS_PER_BIT * 10);
        end
    endtask

    // Send invalid UART byte
    task send_bad_byte;
        input [7:0] data;
        integer i;

        begin
            // Start bit
            rx = 0;
            #(CLKS_PER_BIT * 10);

            // Data bits
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #(CLKS_PER_BIT * 10);
            end

            // INVALID stop bit
            rx = 0;
            #(CLKS_PER_BIT * 10);

            // Return to idle
            rx = 1;
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("simulation/tb_uart_rx.vcd");
        $dumpvars(0, tb_uart_rx);

        rst = 1;
        rx = 1;

        #100;
        rst = 0;

        #100;

        // Test 1: Valid frame
        $display("TEST 1: VALID FRAME");
        send_byte(8'b01010011);

        #200;

        // Test 2: Invalid stop bit
        $display("TEST 2: INVALID STOP BIT");
        send_bad_byte(8'b10101010);

        #500;

        $display("SIMULATION COMPLETED");
        $finish;

    end

    // Monitor
    initial begin
        $monitor("Time=%0t | RX=%b | RX_DATA=%b | RX_DONE=%b | RX_BUSY=%b",
                 $time, rx, rx_data, rx_done, rx_busy);
    end

endmodule
