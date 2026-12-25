`timescale 1ns/1ps

module tb_baud_generator;

    reg clk;
    reg rst;
    wire baud_tick;

    // DUT instantiation
    baud_generator dut (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // 50 MHz clock (20 ns period)
    always #10 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;

        #40;
        rst = 0;

        // Run simulation for enough clock cycles
        #120000;

        $finish;

    end

    always @(negedge clk) begin
    if (baud_tick)
        $display("Baud tick detected at time=%0t", $time);
end
endmodule