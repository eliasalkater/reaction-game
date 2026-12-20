`default_nettype none

module step3_clean #(parameter DEBOUNCE_CYCLES = 270_000) (
    input  wire clk,
    input  wire btn1_n,        // raw button: 0 = pressed (active-low)
    output wire btn_pressed   // 1 for exactly ONE clock per real press
);

    reg [1:0] sync = 2'b0;
    reg [18:0] counter = 19'b0;
    reg btn_stable = 1'b0;
    reg btn_stable_prev = 1'b0;

    assign btn_pressed = btn_stable & ~btn_stable_prev;

    always @(posedge clk) begin

        sync[0] <= ~btn1_n;
        sync[1] <= sync[0];
        btn_stable_prev <= btn_stable;

        if (sync[1] != btn_stable) begin

            if (counter == DEBOUNCE_CYCLES - 1) begin
                btn_stable <= sync[1];
                counter <= 0;

            end else begin

                counter <= counter + 1;

            end
        end else begin

            counter <= 0;

        end
    end

endmodule