`default_nettype none

module step3_top (
    input  wire       clk,     // 27 MHz, pin 52
    input  wire       btn1_n,   // raw button, active-low
    output wire [5:0] led_n    // 6 LEDs, active-low
);

    // Wire between the button cleaner and the counter
    wire btn_pressed;

    // 1. The button cleaner (your module), default 10 ms debounce
    step3_clean u_button (
        .clk(clk),
        .btn1_n(btn1_n),
        .btn_pressed(btn_pressed)
    );

    // 2. Count one per clean press
    reg [5:0] count = 6'd0;

    always @(posedge clk) begin
        if (btn_pressed)
            count <= count + 1'b1;
    end

    // 3. LEDs are active-low: invert so a 1 in count lights the LED
    assign led_n = ~count;

endmodule