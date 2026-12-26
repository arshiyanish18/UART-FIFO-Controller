module uart_fifo_tx #(
    parameter DEPTH = 16
) (
    input wire clk,
    input wire rst,
    input wire baud_tick,

    input wire [7:0] fifo_dout,
    input wire fifo_empty,
    output reg fifo_rd_en,

    output wire tx,
    output wire tx_busy,
    output wire tx_done
);
    // UART TX control signals
    reg tx_start;
    reg [7:0] tx_data;

    // FSM states
    localparam IDLE  = 2'b00;
    localparam READ  = 2'b01;
    localparam SEND  = 2'b10;
    localparam WAIT  = 2'b11;

    reg [1:0] state;
        always @(posedge clk) begin
        if (rst) begin
            state       <= IDLE;
            fifo_rd_en  <= 0;
            tx_start    <= 0;
            tx_data     <= 0;
        end
        else begin
            case (state)

                IDLE: begin
                    fifo_rd_en <= 0;
                    tx_start   <= 0;

                    if (!fifo_empty) begin
                        fifo_rd_en <= 1;
                        state <= READ;
                    end
                end

                READ: begin
                    fifo_rd_en <= 0;
                    state <= SEND;
                end

                SEND: begin
                    tx_data  <= fifo_dout;
                    tx_start <= 1;
                    state <= WAIT;
                end

                WAIT: begin
                    tx_start <= 0;

                    if (tx_done)
                        state <= IDLE;
                end

            endcase
        end
    end
        // UART Transmitter instance
    uart_tx tx_inst (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

endmodule