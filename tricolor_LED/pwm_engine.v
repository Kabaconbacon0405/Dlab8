module pwm_engine(
    input clk,
    input rst_n,
    input [6:0] r_duty,
    input [6:0] g_duty,
    input [6:0] b_duty,
    output reg LED_R,
    output reg LED_G,
    output reg LED_B
);

    reg [6:0] pwm_cnt;
    
    // THE PRESCALER: Slows the PWM down to a silky-smooth 1kHz
    reg [9:0] prescaler; 

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pwm_cnt <= 7'd0;
            prescaler <= 10'd0;
            LED_R <= 1'b0;
            LED_G <= 1'b0;
            LED_B <= 1'b0;
        end else begin
            
            // 1. The Prescaler (Waits 1,000 clock ticks)
            if (prescaler == 10'd999) begin
                prescaler <= 10'd0;
                
                // 2. The 0 to 99 Counter (Only updates when prescaler fires)
                if (pwm_cnt == 7'd99) pwm_cnt <= 7'd0;
                else pwm_cnt <= pwm_cnt + 7'd1;
                
            end else begin
                prescaler <= prescaler + 10'd1;
            end
            
            // 3. The Comparators (Constantly driving the physical pins)
            LED_R <= (pwm_cnt < r_duty) ? 1'b1 : 1'b0;
            LED_G <= (pwm_cnt < g_duty) ? 1'b1 : 1'b0;
            LED_B <= (pwm_cnt < b_duty) ? 1'b1 : 1'b0;
            
        end
    end
    
endmodule