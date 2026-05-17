module gradient_fsm(
    input clk,
    input rst_n,
    input fade_tick,
    output reg [6:0] r_duty,
    output reg [6:0] g_duty,
    output reg [6:0] b_duty
);

    reg [2:0] state;

    // State Encodings (The 6 Phases)
    localparam RED_TO_YEL = 3'd0;
    localparam YEL_TO_GRN = 3'd1;
    localparam GRN_TO_CYN = 3'd2;
    localparam CYN_TO_BLU = 3'd3;
    localparam BLU_TO_PUR = 3'd4;
    localparam PUR_TO_RED = 3'd5;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // 1. Initialize to red
            state  <= RED_TO_YEL;
            r_duty <= 7'd50;
            g_duty <= 7'd0;
            b_duty <= 7'd0;
        end else if (fade_tick) begin
            // 2. Only shift colors when the pulse arrives
            case (state)
                
                RED_TO_YEL: begin
                    // Target: Yellow (R:25, G:25, B:0)
                    // Action: Drop Red, Boost Green
                    r_duty <= r_duty - 7'd1;
                    g_duty <= g_duty + 7'd1;
                    
                    if (g_duty == 7'd24) state <= YEL_TO_GRN;
                end
                
                YEL_TO_GRN: begin
                    // Target: Green (R:0, G:50, B:0)
                    // Action: Drop Red to 0, Boost Green to 50
                    r_duty <= r_duty - 7'd1;
                    g_duty <= g_duty + 7'd1;
                    
                    if (r_duty == 7'd1) state <= GRN_TO_CYN;
                end

                GRN_TO_CYN: begin
                    g_duty <= g_duty - 7'd1;
                    b_duty <= b_duty + 7'd1;
                    if (b_duty == 7'd24) state <= CYN_TO_BLU;
                end
                CYN_TO_BLU: begin
                    g_duty <= g_duty - 7'd1;
                    b_duty <= b_duty + 7'd1;
                    if (g_duty == 7'd1) state <= BLU_TO_PUR;
                end
                BLU_TO_PUR: begin 
                    b_duty <= b_duty - 7'd1;
                    r_duty <= r_duty + 7'd1;
                    if (r_duty == 7'd24) state <= PUR_TO_RED;
                end
                PUR_TO_RED: begin
                    b_duty <= b_duty - 7'd1;
                    r_duty <= r_duty + 7'd1;
                    if (b_duty == 7'd1) state <= RED_TO_YEL;
                end

                default: state <= RED_TO_YEL;
            endcase
        end
    end

endmodule