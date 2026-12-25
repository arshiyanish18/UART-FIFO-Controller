
module uart_tx (

    input wire clk,
    input wire rst,
    input wire baud_tick,

    input wire tx_start,
    input wire [7:0] tx_data,

    output reg tx,
    output reg tx_busy,
    output reg tx_done

);
localparam IDLE      = 3'b000;
localparam START_WAIT = 3'b001;
localparam START     = 3'b010;
localparam DATA      = 3'b011;
localparam STOP      = 3'b100;
localparam STOP_WAIT = 3'b101;

reg [2:0] state;
reg [7:0] tx_shift_reg;
reg [2:0] bit_count;


always @(posedge clk) begin

    if (rst) begin
        state        <= IDLE;
        tx           <= 1'b1;
        tx_busy      <= 1'b0;
        tx_done      <= 1'b0;
        tx_shift_reg <= 8'b0;
        bit_count    <= 3'b0;
    end

    else begin

        tx_done <= 1'b0;

        case (state)

            IDLE: begin
                tx <= 1'b1;
                tx_busy <= 1'b0;

                if (tx_start) begin
                    tx_shift_reg <= tx_data;
                    bit_count <= 0;
                    tx_busy <= 1'b1;
                    state <= START_WAIT;
                end
            end

            START_WAIT: begin
                if (baud_tick) begin
                    tx <= 1'b0;
                    state <= START;
                end
            end

            START: begin
                if (baud_tick) begin
                    tx <= tx_shift_reg[0];
                    tx_shift_reg <= tx_shift_reg >> 1;
                    bit_count <= 1;
                    state <= DATA;
                end
            end

            DATA: begin
                if (baud_tick) begin
                    tx <= tx_shift_reg[0];
                    tx_shift_reg <= tx_shift_reg >> 1;

                    if (bit_count == 7) begin
                        state <= STOP;
                    end
                    else begin
                        bit_count <= bit_count + 1'b1;
                    end
                end
            end

            STOP: begin
                if (baud_tick) begin
                    tx <= 1'b1;
                    state <= STOP_WAIT;
                end
            end

            STOP_WAIT: begin
                if (baud_tick) begin
                    tx_busy <= 1'b0;
                    tx_done <= 1'b1;
                    state <= IDLE;
                end
            end

            default: begin
                state <= IDLE;
                tx <= 1'b1;
                tx_busy <= 1'b0;
            end

        endcase

    end

end

endmodule
