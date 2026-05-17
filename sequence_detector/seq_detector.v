module seq_detector(
    input  [7:0] history,
    output detected
);

    // The Target Sequence: 10101101
    // If the history perfectly matches the pattern, 'detected' becomes 1.
    // Otherwise, it stays 0.
    assign detected = (history == 8'b10101101) ? 1'b1 : 1'b0;

endmodule


// the fsm implemetation
/*
module fsm_detector(
    input clk,
    input rst_n,
    input sample_tick, // Gating pulse, just like before
    input in_bit,      // The 1 or 0 from the AD2
    output detected
);

    reg [3:0] state, next_state;

    localparam S0 = 4'd0; 
    localparam S1 = 4'd1; // Got: 1
    localparam S2 = 4'd2; // Got: 10
    localparam S3 = 4'd3; // Got: 101
    localparam S4 = 4'd4; // Got: 1010
    localparam S5 = 4'd5; // Got: 10101
    localparam S6 = 4'd6; // Got: 101011
    localparam S7 = 4'd7; // Got: 1010110
    localparam S8 = 4'd8; // Got: 10101101 

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S0;
        end else if (sample_tick) begin
            state <= next_state;
        end
    end

    always @(*) begin
        case (state)
            S0: next_state = in_bit ? S1 : S0; 
            S1: next_state = in_bit ? S1 : S2;
            S2: next_state = in_bit ? S3 : S0; 
            S3: next_state = in_bit ? S1 : S4;
            S4: next_state = in_bit ? S5 : S0; 
            S5: next_state = in_bit ? S6 : S4;
            S6: next_state = in_bit ? S1 : S7;
            S7: next_state = in_bit ? S8 : S0;
            S8: next_state = in_bit ? S1 : S4;
            
            default: next_state = S0;
        endcase
    end

    assign detected = (state == S8) ? 1'b1 : 1'b0;

endmodule

*/