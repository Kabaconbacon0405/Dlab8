module data_sampler(
    input clk,
    input rst_n,
    input sample_tick, // The slow pulse that matches the AD2 Baud Rate
    input in_bit,     // The raw 1 or 0 from the Pmod pin
    output reg [7:0] history
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Clear the history (and the 8 LEDs) on reset
            history <= 8'b0000_0000; 
        end else if (sample_tick) begin
            history <= {history[6:0], in_bit};
            
        end
    end

endmodule