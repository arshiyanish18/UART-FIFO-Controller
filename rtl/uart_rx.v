

module uart_rx #(
    parameter CLKS_PER_BIT = 5208
) (

    input wire clk,
    input wire rst,
    input wire rx,

    output reg [7:0] rx_data,
    output reg rx_done,
    output reg rx_busy

);

localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

localparam HALF_BIT = CLKS_PER_BIT / 2;

reg [1:0] state;
reg [12:0] clk_count;
reg [2:0] bit_count;
reg [7:0] shift_reg;

reg rx_sync1;
reg rx_sync2;


// RX SYNCHRONIZER
always @(posedge clk) begin

    if (rst) begin
        rx_sync1 <= 1'b1;
        rx_sync2 <= 1'b1;
    end

    else begin
        rx_sync1 <= rx;
        rx_sync2 <= rx_sync1;
    end

end


// MAIN UART RX FSM
always @(posedge clk) begin

    if (rst) begin

        state     <= IDLE;
        clk_count <= 0;
        bit_count <= 0;
        shift_reg <= 0;
        rx_data   <= 0;
        rx_done   <= 0;
        rx_busy   <= 0;

    end

    else begin

        case (state)

            // IDLE STATE
            IDLE: begin

                rx_done <= 0;

                if (rx_sync2 == 1'b0) begin
                    state <= START;
                    clk_count <= 0;
                    rx_busy <= 1;
                end

            end


            // START STATE
            START: begin

                if (clk_count < HALF_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end

                else begin
                    clk_count <= 0;

                    if (rx_sync2 == 0) begin
                        state <= DATA;
                        bit_count <= 0;
                    end

                    else begin
                        state <= IDLE;
                        rx_busy <= 0;
                    end

                end

            end


            // DATA STATE
            DATA: begin

                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end

                else begin
                    clk_count <= 0;

                    shift_reg[bit_count] <= rx_sync2;

                    if (bit_count < 7) begin
                        bit_count <= bit_count + 1;
                    end

                    else begin
                        bit_count <= 0;
                        state <= STOP;
                    end

                end

            end


            // STOP STATE
            STOP: begin

                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end

                else begin
                    clk_count <= 0;

                    if (rx_sync2 == 1) begin
                        rx_data <= shift_reg;
                        rx_done <= 1;
                    end

                    state <= IDLE;
                    rx_busy <= 0;

                end

            end

        endcase

    end

end

endmodule
