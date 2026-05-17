module seg_scan(
    input clk,
    input rst_n,
    input mux_tick,
    input [3:0] digit_tens,
    input [3:0] digit_ones,
    output reg [7:0] AN,
    output [6:0] seg,
    output DP
);

    reg toggle;
    reg [3:0] current_digit;

    // --- 1. THE TOGGLE LOGIC ---
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            toggle <= 1'b0;
            AN     <= 8'b1111_1111; // All OFF
            current_digit <= 4'd0;
        end else if (mux_tick) begin
            toggle <= ~toggle; // Flip the state
            
            if (toggle == 1'b0) begin
                // Phase 0: Activate Right Digit (AN0)
                AN <= 8'b1111_1110; 
                current_digit <= digit_ones;
            end else begin
                // Phase 1: Activate Left Digit (AN1)
                AN <= 8'b1111_1101; 
                current_digit <= digit_tens;
            end
        end
    end

    // --- 2. THE DECODER INSTANTIATION ---
    seg_dcdr u_decoder(
        .hex_val(current_digit),
        .seg_out(seg),
        .DP(DP)
    );

endmodule