`default_nettype none

module step2_blink #(parameter HALF_PERIOD = 13_500_000) (
    input wire clk,
    output wire [5:0] led_n
);

    reg [23:0] counter = 0;
    reg led_state = 0;

    always @(posedge clk) begin
        if (counter == HALF_PERIOD - 1 ) begin
            counter <= 0;
            led_state <= ~led_state;
        end else begin
            counter <= counter + 1;
        end
    end

    assign led_n[0] = ~led_state;
    assign led_n[5:1] = 5'b11111;

endmodule