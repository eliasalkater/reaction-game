`default_nettype none

module step1_buttons (
    input wire btn1_n,
    input wire btn2_n,
    output wire [5:0] led_n
);

    wire pressed1, pressed2;
    assign pressed1 = ~btn1_n;
    assign pressed2 = ~btn2_n;

    assign led_n[0] = ~pressed1;
    assign led_n[1] = ~pressed2;
    assign led_n[2] = ~(pressed1 & pressed2);
    assign led_n[3] = ~(pressed1 | pressed2);
    assign led_n[4] = ~(pressed1 ^ pressed2);
    assign led_n[5] = 1'b1;
endmodule
