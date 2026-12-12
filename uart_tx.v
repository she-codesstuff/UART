// UART transmitter: 1 start bit, 8 data bits (LSB first), 1 stop bit
`timescale 1ns/1ps
module uart_tx #(parameter CLKS_PER_BIT = 8) (
    input        clk,
    input        rst,       // reset, active high
    input        start,     // pulse to send a byte
    input  [7:0] data,
    output       tx,        // serial line, high when idle
    output       busy
);
    localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;
`ifdef BUG
    localparam LAST_BIT = 6;    // planted bug: sends only 7 bits
`else
    localparam LAST_BIT = 7;
`endif

    reg [1:0]  state;
    reg [15:0] clk_count;       // times the length of one bit
    reg [2:0]  bit_index;       // which data bit is being sent
    reg [7:0]  saved;           // copy of data, so the input may change

    wire bit_done = (clk_count == CLKS_PER_BIT - 1);

    assign busy = (state != IDLE);
    assign tx   = (state == START) ? 1'b0 :
                  (state == DATA)  ? saved[bit_index] : 1'b1;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            clk_count <= 0;
            bit_index <= 0;
        end else if (state == IDLE) begin
            clk_count <= 0;
            bit_index <= 0;
            if (start) begin
                saved <= data;
                state <= START;
            end
        end else if (!bit_done) begin
            clk_count <= clk_count + 1;
        end else begin
            clk_count <= 0;
            case (state)
                START: state <= DATA;
                DATA:  if (bit_index == LAST_BIT) state <= STOP;
                       else bit_index <= bit_index + 1;
                default: state <= IDLE;    // STOP finished
            endcase
        end
    end
endmodule
