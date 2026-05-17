module seg_dcdr(
    input      [3:0] hex_val,
    output reg [6:0] seg_out, // Maps exactly to {CA, CB, CC, CD, CE, CF, CG}
    output DP
);
    assign DP = 1'd1;
    // Active-Low Logic: 0 turns the segment ON, 1 turns it OFF.
    always @(*) begin
        case(hex_val)
            //                      CA CB CC CD CE CF CG
            4'h0: seg_out = 7'b0_00_0_00_1; 
            4'h1: seg_out = 7'b1_00_1_11_1; 
            4'h2: seg_out = 7'b0_01_0_01_0; 
            4'h3: seg_out = 7'b0_00_0_11_0; 
            4'h4: seg_out = 7'b1_00_1_10_0; 
            4'h5: seg_out = 7'b0_10_0_10_0; 
            4'h6: seg_out = 7'b0_10_0_00_0; 
            4'h7: seg_out = 7'b0_00_1_11_1; 
            4'h8: seg_out = 7'b0_00_0_00_0; 
            4'h9: seg_out = 7'b0_00_0_10_0; 
            4'ha: seg_out = 7'b1_11_1_11_1;
            4'hb: seg_out = 7'b1_11_1_11_1; 
            4'hc: seg_out = 7'b1_11_1_11_1; 
            4'hd: seg_out = 7'b1_11_1_11_1;
            4'he: seg_out = 7'b1_11_1_11_1; 
            4'hf: seg_out = 7'b1_11_1_11_1; 
            default: seg_out = 7'b1_11_1_11_1; // All OFF (Safety fallback)
        endcase
    end

endmodule