

`timescale 1ns/1ps

module tb_fifo;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [7:0] din;

    wire [7:0] dout;
    wire full;
    wire empty;

    // FIFO instantiation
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

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        // Waveform generation
        $dumpfile("simulation/waveforms/fifo.vcd");
        $dumpvars(0, tb_fifo);

        // Initialize signals
        clk   = 0;
        rst   = 1;
        wr_en = 0;
        rd_en = 0;
        din   = 0;

        // Reset FIFO
        #10;
        rst = 0;

        // Write 12 bytes
        @(negedge clk);
        wr_en = 1;

        for (integer i = 0; i < 12; i = i + 1) begin
            din = i;
            @(negedge clk);
        end

        wr_en = 0;

        // Read 8 bytes
        rd_en = 1;

        repeat (8) begin
            @(posedge clk);
            #1;
            $display("First read: %h", dout);
        end

        @(negedge clk);
        rd_en = 0;

        // Write 8 more bytes
        wr_en = 1;

        for (integer i = 12; i < 20; i = i + 1) begin
            din = i;
            @(negedge clk);
        end

        wr_en = 0;

        // Read remaining 12 bytes
        rd_en = 1;

        repeat (12) begin
            @(posedge clk);
            #1;
            $display("Final read: %h", dout);
        end

        @(negedge clk);
        rd_en = 0;

        #10;
        $finish;

    end

endmodule
