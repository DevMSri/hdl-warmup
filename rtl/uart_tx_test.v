// Sends "F15 OK" over UART (115200 baud, 8N1) about every 0.67 s.
module uart_tx_test (
    input  wire clk,      // 25 MHz, ball P6
    output wire uart_tx   // expected FPGA-to-DAPLink line, ball F15
);

    localparam [7:0] LAST_TICK = 8'd216;  // 25 MHz / 115200 = 217 clocks per bit

    reg [7:0]  ticks = 0;
    reg [3:0]  bit_n = 0;        // 0 start, 1-8 data, 9 stop
    reg [2:0]  char_n = 0;
    reg [9:0]  frame = 10'h3FF;  // idle high
    reg [23:0] gap = 0;
    reg        busy = 0;

    function [7:0] msg(input [2:0] n);
        case (n)
            3'd0: msg = "F";
            3'd1: msg = "1";
            3'd2: msg = "5";
            3'd3: msg = " ";
            3'd4: msg = "O";
            3'd5: msg = "K";
            3'd6: msg = 8'h0D;
            default: msg = 8'h0A;
        endcase
    endfunction

    always @(posedge clk) begin
        if (!busy) begin
            gap <= gap + 1'b1;
            if (&gap) begin
                busy   <= 1'b1;
                char_n <= 0;
                bit_n  <= 0;
                ticks  <= 0;
                frame  <= {1'b1, msg(3'd0), 1'b0};
            end
        end else if (ticks != LAST_TICK) begin
            ticks <= ticks + 1'b1;
        end else begin
            ticks <= 0;
            if (bit_n != 4'd9) begin
                bit_n <= bit_n + 1'b1;
                frame <= {1'b1, frame[9:1]};
            end else if (char_n != 3'd7) begin
                bit_n  <= 0;
                char_n <= char_n + 1'b1;
                frame  <= {1'b1, msg(char_n + 3'd1), 1'b0};
            end else begin
                busy <= 1'b0;
            end
        end
    end

    assign uart_tx = frame[0];

endmodule
