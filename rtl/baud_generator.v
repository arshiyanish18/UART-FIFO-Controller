module baud_generator #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    output reg baud_tick
);
localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

localparam COUNTER_WIDTH = $clog2(CLKS_PER_BIT);

reg [COUNTER_WIDTH-1:0] counter;
always @(posedge clk) begin

    if (rst) begin
        counter   <= 0;
        baud_tick <= 0;
    end

    else if (counter == CLKS_PER_BIT - 1) begin
        counter   <= 0;
        baud_tick <= 1;
    end

    else begin
        counter   <= counter + 1'b1;
        baud_tick <= 0;
    end

end

endmodule