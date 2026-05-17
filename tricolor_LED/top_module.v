module top_module #(
    parameter FADE_MAX = 20'd999_999
)(
    input  sys_clk,
    input  sys_rst_n,
    output LED_R,
    output LED_G,
    output LED_B
);

    // --- 1. THE INLINE FADE TIMER (10ms Tick) ---
    // 100MHz clock * 10ms = 1,000,000 cycles.
    // 20-bit register is needed to hold 1,000,000.
    reg [19:0] fade_cnt;
    reg fade_tick;

    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            fade_cnt  <= 20'd0;
            fade_tick <= 1'b0;
        end else begin
            if (fade_cnt == FADE_MAX) begin
                fade_cnt  <= 20'd0;
                fade_tick <= 1'b1;
            end else begin
                fade_cnt  <= fade_cnt + 20'd1;
                fade_tick <= 1'b0;
            end
        end
    end

    wire [6:0] r_duty;
    wire [6:0] g_duty;
    wire [6:0] b_duty;

    gradient_fsm u_fsm (
        .clk(sys_clk),
        .rst_n(sys_rst_n),
        .fade_tick(fade_tick),
        .r_duty(r_duty),
        .g_duty(g_duty),
        .b_duty(b_duty)
    );

    pwm_engine u_pwm (
        .clk(sys_clk),
        .rst_n(sys_rst_n),
        .r_duty(r_duty),
        .g_duty(g_duty),
        .b_duty(b_duty),
        .LED_R(LED_R),
        .LED_G(LED_G),
        .LED_B(LED_B)
    );

endmodule