// Input-only check: nothing here drives a UART pin.
module uart_probe (
    input wire clk,       // 25 MHz, ball P6
    input wire uart_rx,   // expected DAPLink-to-FPGA line, ball G12
    output wire led       // ball P11
);

    reg [1:0] sync = 2'b11;
    reg [22:0] hold = 0;

    always @(posedge clk) begin
        sync <= {sync[0], uart_rx};

        if (sync == 2'b10)
            hold <= {23{1'b1}};
        else if (hold != 0)
            hold <= hold - 1'b1;
    end

    assign led = (hold != 0);

endmodule
