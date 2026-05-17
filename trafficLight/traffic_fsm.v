module traffic_fsm(
    input clk,
    input rst_n,
    input sec_tick,         // The 1Hz pulse from your top module
    output reg [3:0] digit_tens,
    output reg [3:0] digit_ones,
    output reg [1:0] r_duty, // 2-bit PWM target (0=0%, 1=25%, 2=50%)
    output reg [1:0] g_duty,
    output reg [1:0] b_duty
);

    reg [1:0] state;
    
    // State Encodings
    localparam RED    = 2'd0;
    localparam YELLOW = 2'd1;
    localparam GREEN  = 2'd2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // 1. Initialize to Red, 10 Seconds
            state      <= RED;
            digit_tens <= 4'd1;
            digit_ones <= 4'd0; 
            r_duty     <= 2'd2; // 50% Red
            g_duty     <= 2'd0;
            b_duty     <= 2'd0;
        end else if (sec_tick) begin
            
            // --- THE TRANSITION CHECK ---
            if (digit_tens == 4'd0 && digit_ones == 4'd1) begin
                case (state)
                    RED: begin
                        state      <= YELLOW;
                        digit_tens <= 4'd0;
                        digit_ones <= 4'd5; // Load 5
                        r_duty     <= 2'd1; // 25% Red
                        g_duty     <= 2'd1; // 25% Green makes Yellow!
                        b_duty     <= 2'd0;
                    end
                    YELLOW: begin
                        state      <= GREEN;
                        digit_tens <= 4'd1;
                        digit_ones <= 4'd0; // Load 10
                        r_duty     <= 2'd0;
                        g_duty     <= 2'd2; // 50% Green
                        b_duty     <= 2'd0;
                    end
                    GREEN: begin
                        state      <= RED;
                        digit_tens <= 4'd1;
                        digit_ones <= 4'd0; // Load 10
                        r_duty     <= 2'd2; // 50% Red
                        g_duty     <= 2'd0;
                        b_duty     <= 2'd0;
                    end
                    default: state <= RED;
                endcase
                
            // --- THE COUNTDOWN MATH (BCD) ---
            end else begin
                // If we hit a flat zero on the ones place (e.g., 10), we must borrow.
                if (digit_ones == 4'd0) begin
                    digit_ones <= 4'd9;
                    digit_tens <= digit_tens - 4'd1;
                end else begin
                    // Otherwise, just tick down the ones place.
                    digit_ones <= digit_ones - 4'd1;
                end
            end
            
        end
    end

endmodule