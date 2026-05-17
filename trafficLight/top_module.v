module top_module #(
    parameter MAX_SEC = 27'd99_999_999, 
    parameter MAX_MUX = 17'd99_999      
)(
    input  sys_clk,
    input  sys_rst_n,
    output LED_R,
    output LED_G,
    output LED_B,
    output [7:0] AN,
    output [6:0] seg,
    output DP 
);

    assign DP = 1'b1; // Force OFF

    // --- 1. THE TIMERS ---
    reg [26:0] sec_cnt; 
    reg sec_tick;       
    
    reg [16:0] mux_cnt;
    reg mux_tick;       

    // 1Hz Timer
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            sec_cnt <= 27'd0;
            sec_tick <= 1'b0;
        end else begin
            if (sec_cnt >= MAX_SEC) begin
                sec_cnt <= 27'd0;
                sec_tick <= 1'b1; // 1-cycle pulse!
            end else begin
                sec_cnt <= sec_cnt + 27'd1;
                sec_tick <= 1'b0; // Immediately drop to 0
            end
        end
    end

    // 1kHz Timer
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            mux_cnt <= 17'd0;
            mux_tick <= 1'b0;
        end else begin
            if (mux_cnt >= MAX_MUX) begin
                mux_cnt <= 17'd0;
                mux_tick <= 1'b1; // 1-cycle pulse!
            end else begin
                mux_cnt <= mux_cnt + 17'd1;
                mux_tick <= 1'b0; // Immediately drop to 0
            end
        end
    end

    // --- 2. THE TRAFFIC FSM ---
    wire [3:0] digit_tens, digit_ones;
    wire [1:0] r_duty, g_duty, b_duty;

    traffic_fsm u_fsm(
        .clk(sys_clk),
        .rst_n(sys_rst_n),
        .sec_tick(sec_tick),
        .digit_tens(digit_tens),
        .digit_ones(digit_ones),
        .r_duty(r_duty),
        .g_duty(g_duty),
        .b_duty(b_duty)
    );

    // --- 3. THE 2-BIT INLINE PWM ---
    reg [1:0] pwm_cnt;
    always @(posedge sys_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            pwm_cnt <= 2'd0;
        end else if (mux_tick) begin
            pwm_cnt <= pwm_cnt + 2'd1; 
        end
    end

    assign LED_R = (!sys_rst_n) ? 1'b0 : ((pwm_cnt < r_duty) ? 1'b1 : 1'b0);
    assign LED_G = (!sys_rst_n) ? 1'b0 : ((pwm_cnt < g_duty) ? 1'b1 : 1'b0);
    assign LED_B = (!sys_rst_n) ? 1'b0 : ((pwm_cnt < b_duty) ? 1'b1 : 1'b0);

    // --- 4. THE 7-SEGMENT SCANNER ---
    seg_scan u_scan(
        .clk(sys_clk),
        .rst_n(sys_rst_n),
        .mux_tick(mux_tick),
        .digit_tens(digit_tens),
        .digit_ones(digit_ones),
        .AN(AN),
        .seg(seg)
    );

endmodule