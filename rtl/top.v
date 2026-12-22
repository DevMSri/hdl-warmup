module top (
    input wire clk,    // 25 MHz oscillator, ball P6
    output wire led    // user LED, ball P11
);

    reg [24:0] count = 0;

    always @(posedge clk)
        count <= count + 1'b1;

    assign led = count[24];   // toggles about every 0.67 s

endmodule
